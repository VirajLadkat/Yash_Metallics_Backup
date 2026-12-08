CLASS zcl_auto_miro DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_miro_item,
             supplierinvoiceitem         TYPE string,
             purchaseorder               TYPE string,
             purchaseorderitem           TYPE string,
             referencedocument           TYPE string,
             referencedocumentitem       TYPE string,
             referencedocumentfiscalyear TYPE string,
             taxcode                     TYPE string,
             documentcurrency            TYPE string,
             supplierinvoiceitemamount   TYPE string,
             purchaseorderquantityunit   TYPE string,
             quantityinpurchaseorderunit TYPE string,
             serviceentrysheet           TYPE string,
             serviceentrysheetitem       TYPE string,
           END OF ty_miro_item.

    TYPES tt_miro_item TYPE TABLE OF ty_miro_item
      WITH NON-UNIQUE KEY purchaseorder purchaseorderitem.

    TYPES: BEGIN OF ty_miro_whtax,
             withholdingtaxtype             TYPE string,
             withholdingtaxcode             TYPE string,
             documentcurrency               TYPE string,
             whldgtxbaseamtindoccry         TYPE string,
             mnllyenteredwhldgtxamtindoccry TYPE string,
             whldgtaxbaseisenteredmanually  TYPE string,
             whldgtaxisenteredmanually      TYPE string,
           END OF ty_miro_whtax.

    TYPES tt_miro_whtax TYPE TABLE OF ty_miro_whtax
      WITH NON-UNIQUE KEY withholdingtaxtype withholdingtaxcode.

    TYPES: BEGIN OF ty_miro_payload,
             companycode                   TYPE string,
             documentdate                  TYPE string,
             accountingdocumenttype        TYPE string,
             postingdate                   TYPE string,
             supplierinvoiceidbyinvcgparty TYPE string,
             invoicingparty                TYPE string,
             documentcurrency              TYPE string,
             invoicegrossamount            TYPE string,
             taxiscalculatedautomatically  TYPE string,
             paymentterms                  TYPE string,
             taxdeterminationdate          TYPE string,
             documentheadertext            TYPE string,
             businessplace                 TYPE string,
             businesssectioncode           TYPE string,
             _itemswithporeference         TYPE tt_miro_item,
             _withholdingtaxes             TYPE tt_miro_whtax,
           END OF ty_miro_payload.

    TYPES: BEGIN OF ty_miro_request,
             purchaseorder     TYPE string,
             materialdocument  TYPE string,
             serviceentrysheet TYPE string,
             payload           TYPE ty_miro_payload,
           END OF ty_miro_request.

    TYPES ty_miro_requests TYPE STANDARD TABLE OF ty_miro_request
      WITH NON-UNIQUE DEFAULT KEY.

    " Response structure - error item
    TYPES: BEGIN OF ty_error_item,
             supplierinvoiceitem TYPE string,
             errorcode           TYPE string,
             errormessage        TYPE string,
           END OF ty_error_item.

    TYPES tt_error_items TYPE TABLE OF ty_error_item
      WITH NON-UNIQUE DEFAULT KEY.

    " Response structure - error record
    TYPES: BEGIN OF ty_error_record,
             purchaseorder     TYPE string,
             materialdocument  TYPE string,
             serviceentrysheet TYPE string,
             errortype         TYPE string,
             errorcode         TYPE string,
             status            TYPE string,
             items             TYPE tt_error_items,
           END OF ty_error_record.

    TYPES tt_error_records TYPE TABLE OF ty_error_record
      WITH NON-UNIQUE DEFAULT KEY.

    " Response structure - success record
    TYPES: BEGIN OF ty_success_record,
             purchaseorder      TYPE string,
             materialdocument   TYPE string,
             serviceentrysheet  TYPE string,
             fiinvoiceno        TYPE string,
             accountingdocument TYPE string,
             year               TYPE string,
             status             TYPE string,
           END OF ty_success_record.

    TYPES tt_success_records TYPE TABLE OF ty_success_record
      WITH NON-UNIQUE DEFAULT KEY.

    " Full response structure
    TYPES: BEGIN OF ty_response,
             success TYPE tt_success_records,
             errors  TYPE tt_error_records,
           END OF ty_response.

    INTERFACES if_http_service_extension .

  PROTECTED SECTION.
  PRIVATE SECTION.

    METHODS extract_error_code
      IMPORTING
        iv_message     TYPE string
      RETURNING
        VALUE(rv_code) TYPE string.

ENDCLASS.



CLASS ZCL_AUTO_MIRO IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    response->set_header_field( i_name = 'Access-Control-Allow-Origin'
                                i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials'
                                i_value = 'true' ).

    DATA ls_invoice TYPE STRUCTURE FOR ACTION IMPORT
         i_supplierinvoicetp~create.
    DATA lt_invoice TYPE TABLE FOR ACTION IMPORT
         i_supplierinvoicetp~create.

    DATA: lv_error_msg   TYPE string,
          lv_success_msg TYPE string,
          lv_msg_text    TYPE string,
          lv_po_prefix   TYPE string,
          lv_any_failed  TYPE abap_bool VALUE abap_false.

    " Accumulates every HEADER-level message for the current PO so that
    " multiple errors are all reported back, joined by newline, instead
    " of the last one silently overwriting the others.
    DATA: lt_header_msgs TYPE STANDARD TABLE OF string WITH EMPTY KEY.

    DATA: lr_purchaseorder       TYPE RANGE OF ebeln,
          lv_supplierinvoiceitem TYPE rblgp VALUE 0.

    DATA(lv_payload) = request->get_text( ).

    DATA: lt_miro_requests TYPE ty_miro_requests.

    " Response structure
    DATA: ls_response    TYPE ty_response,
          ls_success_rec TYPE ty_success_record,
          ls_error_rec   TYPE ty_error_record,
          ls_error_item  TYPE ty_error_item.

    TYPES: BEGIN OF ty_po_item,
             po                          TYPE ebeln,
             poitem                      TYPE ebelp,
             purchaseorderquantityunit   TYPE zi_grndata_formiro-entryunit,
             quantityinpurchaseorderunit TYPE zi_grndata_formiro-quantityinentryunit,
             taxcode                     TYPE zi_grndata_formiro-taxcode,
           END OF ty_po_item.

    DATA: lt_po_items TYPE STANDARD TABLE OF ty_po_item.

    xco_cp_json=>data->from_string( lv_payload )->write_to(
      REF #( lt_miro_requests ) ).

    TRY.
        " Loop through each PO to be posted
        LOOP AT lt_miro_requests INTO DATA(ls_miro_request).

          CLEAR: ls_invoice, lt_invoice, ls_success_rec, ls_error_rec, lt_header_msgs.

          TRY.
              DATA(lv_cid) = cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ).
            CATCH cx_uuid_error INTO DATA(lx_uuid_error).
              DATA(lv_uuid_error) = lx_uuid_error->get_longtext( ).
              response->set_status( i_code = 500 ).
              response->set_text( lv_uuid_error ).
              RETURN.
          ENDTRY.

          ls_invoice-%cid                                 = lv_cid.
          ls_invoice-%param-companycode                   = ls_miro_request-payload-companycode.
          ls_invoice-%param-documentdate                  = ls_miro_request-payload-documentdate.
          ls_invoice-%param-postingdate                   = ls_miro_request-payload-postingdate.
          ls_invoice-%param-accountingdocumenttype        = ls_miro_request-payload-accountingdocumenttype.
          ls_invoice-%param-supplierinvoiceidbyinvcgparty = to_upper( ls_miro_request-payload-supplierinvoiceidbyinvcgparty ).
          ls_invoice-%param-invoicingparty                = |{ ls_miro_request-payload-invoicingparty ALPHA = IN }|.
          ls_invoice-%param-documentcurrency              = ls_miro_request-payload-documentcurrency.
          ls_invoice-%param-invoicegrossamount            = ls_miro_request-payload-invoicegrossamount.
          ls_invoice-%param-taxiscalculatedautomatically  = COND #( WHEN ls_miro_request-payload-taxiscalculatedautomatically = 'X' THEN abap_true ELSE abap_false ) .
          ls_invoice-%param-paymentterms                  = ls_miro_request-payload-paymentterms.
          ls_invoice-%param-taxdeterminationdate          = ls_miro_request-payload-taxdeterminationdate.
          ls_invoice-%param-documentheadertext            = ls_miro_request-payload-documentheadertext.
          ls_invoice-%param-businessplace                 = ls_miro_request-payload-businessplace.
          ls_invoice-%param-businesssectioncode           = ls_miro_request-payload-businesssectioncode.

          DATA(lv_taxcode_missing) = abap_false.

          IF ls_miro_request-payload-_itemswithporeference
             IS NOT INITIAL.
            LOOP AT ls_miro_request-payload-_itemswithporeference INTO DATA(ls_poitem).

              APPEND VALUE #( LET s = 'I' o = 'EQ' IN
                  sign   = s
                  option = o
                  low    = |{ ls_poitem-purchaseorder ALPHA = IN }| ) TO lr_purchaseorder.

              IF ls_poitem-taxcode IS INITIAL.
                lv_taxcode_missing = abap_true.
              ENDIF.
              lv_supplierinvoiceitem += 1.
              APPEND VALUE #(
                  supplierinvoiceitem         = lv_supplierinvoiceitem
                  purchaseorder               = ls_poitem-purchaseorder
                  purchaseorderitem           = ls_poitem-purchaseorderitem
                  purchaseorderquantityunit   = ls_poitem-purchaseorderquantityunit
                  quantityinpurchaseorderunit = ls_poitem-quantityinpurchaseorderunit
                  referencedocument           = ls_poitem-referencedocument
                  referencedocumentitem       = ls_poitem-referencedocumentitem
                  referencedocumentfiscalyear = ls_poitem-referencedocumentfiscalyear
                  supplierinvoiceitemamount   = ls_poitem-supplierinvoiceitemamount
                  documentcurrency            = ls_poitem-documentcurrency
                  taxcode                     = to_upper( ls_poitem-taxcode )
                  serviceentrysheet           = |{ ls_poitem-serviceentrysheet ALPHA = IN }|
                  serviceentrysheetitem       = |{ ls_poitem-serviceentrysheetitem ALPHA = IN }|
              ) TO ls_invoice-%param-_itemswithporeference.


              APPEND VALUE #(
                  po                          = ls_poitem-purchaseorder
                  poitem                      = ls_poitem-purchaseorderitem
                  quantityinpurchaseorderunit = ls_poitem-quantityinpurchaseorderunit
                  purchaseorderquantityunit   = ls_poitem-purchaseorderquantityunit
                  taxcode                     = ls_poitem-taxcode
              ) TO lt_po_items.

            ENDLOOP.
          ENDIF.

          IF ls_miro_request-payload-_withholdingtaxes
             IS NOT INITIAL.
            LOOP AT ls_miro_request-payload-_withholdingtaxes
                 INTO DATA(ls_whldtax).
              APPEND VALUE #(
                  withholdingtaxtype             = ls_whldtax-withholdingtaxtype
                  withholdingtaxcode             = ls_whldtax-withholdingtaxcode
                  documentcurrency               = ls_whldtax-documentcurrency
                  whldgtxbaseamtindoccry         = ls_whldtax-whldgtxbaseamtindoccry
                  mnllyenteredwhldgtxamtindoccry = ls_whldtax-mnllyenteredwhldgtxamtindoccry
                  whldgtaxbaseisenteredmanually  = COND #( WHEN ls_whldtax-whldgtaxbaseisenteredmanually = 'X' THEN abap_true ELSE abap_false )
                  whldgtaxisenteredmanually      = COND #( WHEN ls_whldtax-whldgtaxisenteredmanually = 'X' THEN abap_true ELSE abap_false )
*                  whldgtxbaseamtindoccry         = 0
*                  mnllyenteredwhldgtxamtindoccry = 0
*                  whldgtaxbaseisenteredmanually  = abap_false
*                  whldgtaxisenteredmanually      = abap_false
              ) TO ls_invoice-%param-_withholdingtaxes.
            ENDLOOP.
          ENDIF.


          SELECT FROM zi_pricingcodition
            FIELDS
              purchaseorder,
              purchaseorderitem,
              pricingdocument,
              pricingdocumentitem,
              conditiontype,
              conditioncategory,
              conditionamount,
              conditioncurrency,
              pricingprocedurecounter,
              pricingprocedurestep,
              freightsupplier,
              orderquantity,
              purchaseorderquantityunit,
              totalamount
            WHERE purchaseorder IN @lr_purchaseorder
          INTO TABLE @DATA(lt_pricingcondition).

          IF lt_pricingcondition IS NOT INITIAL.
            LOOP AT lt_pricingcondition INTO DATA(ls_pricingcondition).
              lv_supplierinvoiceitem += 1.

              DATA(lv_purchaseorderquantityunit)   = VALUE #( lt_po_items[
                                                                po     = ls_pricingcondition-purchaseorder
                                                                poitem = ls_pricingcondition-purchaseorderitem
                                                            ]-purchaseorderquantityunit OPTIONAL ).

              DATA(lv_quantityinpurchaseorderunit) = VALUE #( lt_po_items[
                                                                po     = ls_pricingcondition-purchaseorder
                                                                poitem = ls_pricingcondition-purchaseorderitem
                                                            ]-quantityinpurchaseorderunit OPTIONAL ).

              DATA(lv_taxcode)                     = VALUE #( lt_po_items[
                                                                po     = ls_pricingcondition-purchaseorder
                                                                poitem = ls_pricingcondition-purchaseorderitem
                                                            ]-taxcode OPTIONAL ).
              APPEND VALUE #(
                  supplierinvoiceitem            = lv_supplierinvoiceitem
                  purchaseorder                  = ls_pricingcondition-purchaseorder
                  purchaseorderitem              = ls_pricingcondition-purchaseorderitem
                  purchaseorderquantityunit      = lv_purchaseorderquantityunit
                  quantityinpurchaseorderunit    = lv_quantityinpurchaseorderunit
                  supplierinvoiceitemamount      = ls_pricingcondition-conditionamount * lv_quantityinpurchaseorderunit
                  taxcode                        = lv_taxcode
                  documentcurrency               = ls_miro_request-payload-documentcurrency
                  suplrinvcdeliverycostcndntype  = ls_pricingcondition-conditiontype
                  suplrinvcdeliverycostcndnstep  = ls_pricingcondition-pricingprocedurestep
                  suplrinvcdeliverycostcndncount = ls_pricingcondition-pricingprocedurecounter
                  freightsupplier                = ls_pricingcondition-freightsupplier
               ) TO ls_invoice-%param-_itemswithporeference.
            ENDLOOP.
          ENDIF.

          APPEND ls_invoice TO lt_invoice.
          CLEAR lv_supplierinvoiceitem.
          " Prepare error record structure
          ls_error_rec-purchaseorder = ls_miro_request-purchaseorder.
          ls_error_rec-materialdocument  = ls_miro_request-materialdocument.
          ls_error_rec-serviceentrysheet = ls_miro_request-serviceentrysheet.
          CLEAR ls_error_rec-items.

          " ---- Mandatory Tax Code check (defensive backend guard - the UI
          "      already blocks posting when a row has no Tax Code) ----
          IF lv_taxcode_missing = abap_true.
            lv_any_failed = abap_true.
            ls_error_rec-errortype = 'HEADER'.
            ls_error_rec-errorcode = 'TAX_CODE_MISSING'.
            ls_error_rec-status    = 'Failed - Tax Code is mandatory for all line items'.
            APPEND ls_error_rec TO ls_response-errors.
            CONTINUE. " Skip posting for this PO
          ENDIF.
*          RETURN.
          " ---- post THIS single invoice ----
          MODIFY ENTITIES OF i_supplierinvoicetp
          ENTITY supplierinvoice
          EXECUTE create FROM lt_invoice
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported)
          MAPPED DATA(ls_mapped).

          IF ls_failed IS NOT INITIAL.
            lv_any_failed = abap_true.
            CLEAR lt_header_msgs.

            LOOP AT ls_reported-supplierinvoice INTO DATA(ls_create_msg).
              IF ls_create_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_create_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO DATA(lx_root).
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.

                DATA(lv_error_code) = extract_error_code( lv_msg_text ).
                ls_error_rec-errorcode = lv_error_code.

                FIND REGEX 'item\s+(\d+)' IN lv_msg_text
                     IGNORING CASE
                     SUBMATCHES DATA(lv_item_no).

                IF sy-subrc = 0 AND lv_item_no IS NOT INITIAL.
                  ls_error_rec-errortype = 'LINEITEM'.

                  CLEAR ls_error_item.
                  ls_error_item-supplierinvoiceitem = lv_item_no.
                  ls_error_item-errorcode           = lv_error_code.
                  ls_error_item-errormessage        = lv_msg_text.
                  APPEND ls_error_item TO ls_error_rec-items.
                ELSE.
                  ls_error_rec-errortype = 'HEADER'.
                  APPEND |{ sy-tabix }. Failed - { lv_msg_text }| TO lt_header_msgs.
                ENDIF.
              ENDIF.
            ENDLOOP.

            IF ls_error_rec-items IS INITIAL.
              ls_error_rec-errortype = 'HEADER'.
            ENDIF.

            " Join all HEADER-level messages collected above with a newline
            " so the UI can render every error on its own line.
            IF lt_header_msgs IS NOT INITIAL.
              ls_error_rec-status = concat_lines_of(
                  table = lt_header_msgs
                  sep   = cl_abap_char_utilities=>newline ).
            ELSE.
              ls_error_rec-status = 'Failed - Validation errors occurred'.
            ENDIF.

            APPEND ls_error_rec TO ls_response-errors.
            CONTINUE. " Skip commit for this PO
          ENDIF.

          " ---- commit THIS single invoice ----
          COMMIT ENTITIES
           RESPONSE OF i_supplierinvoicetp
           FAILED DATA(ls_commit_failed)
           REPORTED DATA(ls_commit_reported).

          IF ls_commit_failed IS NOT INITIAL.
            lv_any_failed = abap_true.
            ls_error_rec-errortype = 'HEADER'.
            CLEAR lt_header_msgs.

            LOOP AT ls_commit_reported-supplierinvoice INTO DATA(ls_com_msg).
              IF ls_com_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_com_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.

                DATA(lv_commit_error_code) =
                  extract_error_code( lv_msg_text ).
                ls_error_rec-errorcode = lv_commit_error_code.
                APPEND |Failed - { lv_msg_text }| TO lt_header_msgs.
              ENDIF.
            ENDLOOP.

            " Join all commit-error messages with a newline instead of
            " keeping only the last one.
            IF lt_header_msgs IS NOT INITIAL.
              ls_error_rec-status = concat_lines_of(
                  table = lt_header_msgs
                  sep   = cl_abap_char_utilities=>newline ).
            ELSE.
              ls_error_rec-status = 'Failed - Commit error'.
            ENDIF.

            APPEND ls_error_rec TO ls_response-errors.
          ELSE.
            " Success - extract FI Invoice No and Year
            DATA: lv_fi_invoice_no TYPE string,
                  lv_fi_year       TYPE string.

            LOOP AT ls_commit_reported-supplierinvoice INTO DATA(ls_suc_msg).
              IF ls_suc_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_suc_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.

                IF sy-subrc = 0 AND ls_suc_msg-supplierinvoice IS NOT INITIAL.
                  EXIT. " Found invoice number
                ENDIF.
              ENDIF.
            ENDLOOP.

            DATA(lv_original_ref) = |{ ls_suc_msg-supplierinvoice }{ ls_suc_msg-supplierinvoicefiscalyear }|.

            SELECT SINGLE FROM i_journalentry
                FIELDS accountingdocument
                WHERE originalreferencedocument = @lv_original_ref
                INTO @DATA(lv_accountingdocument).

            CLEAR ls_success_rec.
            ls_success_rec-purchaseorder      = ls_miro_request-purchaseorder.
            ls_success_rec-materialdocument   = ls_miro_request-materialdocument.
            ls_success_rec-serviceentrysheet  = ls_miro_request-serviceentrysheet.
            ls_success_rec-fiinvoiceno        = ls_suc_msg-supplierinvoice.
            ls_success_rec-year               = ls_suc_msg-supplierinvoicefiscalyear.
            ls_success_rec-accountingdocument = lv_accountingdocument.
            ls_success_rec-status             = lv_msg_text.

            APPEND ls_success_rec TO ls_response-success.
          ENDIF.

        ENDLOOP.

        " Convert response to JSON and send back
        DATA(lv_response_json) = xco_cp_json=>data->from_abap(
          ls_response )->to_string( ).

        IF lv_any_failed = abap_true.
          response->set_status( i_code = 400 ).
        ELSE.
          response->set_status( i_code = 201 ).
        ENDIF.

        response->set_text( lv_response_json ).

      CATCH cx_root INTO lx_root.
        DATA(lv_root_error) = lx_root->get_longtext( ).
        response->set_status( i_code = 500 ).
        response->set_text( lv_root_error ).
    ENDTRY.
  ENDMETHOD.


  METHOD extract_error_code.
    " Map common error messages to error codes (best-effort classification only)
    " Using IF/ELSEIF for string pattern matching

    IF iv_message CS 'Enter a tax code'.
      rv_code = 'TAX_CODE_MISSING'.
    ELSEIF iv_message CS 'Net due date' AND iv_message CS 'in the past'.
      rv_code = 'PAST_DUE_DATE'.
    ELSEIF iv_message CS 'Terms of payment to be changed'.
      rv_code = 'PAYMENT_TERMS_MISMATCH'.
    ELSEIF iv_message CS 'Price too high'.
      rv_code = 'PRICE_VARIANCE_EXCEEDED'.
    ELSEIF iv_message CS 'No tax code found'.
      rv_code = 'TAX_CODE_NOT_FOUND'.
    ELSEIF iv_message CS 'Balance not zero'.
      rv_code = 'BALANCE_MISMATCH'.
    ELSEIF iv_message CS 'Maintain tolerance group'.
      rv_code = 'TOLERANCE_GROUP_MISSING'.
    ELSE.
      rv_code = 'VALIDATION_ERROR'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
