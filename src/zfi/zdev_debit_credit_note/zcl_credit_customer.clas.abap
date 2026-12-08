*CLASS zcl_credit_customer DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS zcl_credit_customer IMPLEMENTATION.
*ENDCLASS.

CLASS zcl_credit_customer DEFINITION
  PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

    " ===== Keys sent by frontend on Print click =====
    TYPES: BEGIN OF ty_key,
             company_code             TYPE bukrs,
             accounting_document      TYPE belnr_d,
             fiscal_year              TYPE gjahr,
             accounting_document_item TYPE posnr_acc,
           END OF ty_key,
           tt_keys TYPE STANDARD TABLE OF ty_key WITH EMPTY KEY.

    " ===== One item row -> Table1.Row1[*] =====
    TYPES: BEGIN OF ty_item,
             sr_no          TYPE string,
             product_name   TYPE string,
             quantity       TYPE p LENGTH 13 DECIMALS 3,
             qty_code       TYPE string,
             rate           TYPE p LENGTH 13 DECIMALS 2,
             discount       TYPE p LENGTH 13 DECIMALS 2,
             product_amount TYPE p LENGTH 13 DECIMALS 2,
           END OF ty_item,
           tt_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY.

    " ===== One document = header + items =====
    " Field list matches the CreditNoteData.xsd exactly - note this XSD differs
    " from the DebitNote one: no CompnayLogo/CompnayName in SubformHeader1,
    " and Footer has Remark2 + InvoiceDate but no ewaybillno/Vehicleno/CompanyNamefooter.
    TYPES: BEGIN OF ty_document,
             " SubformHeader1 - own company, sourced directly off zi_credit_note
             " (this CDS already carries company master fields, unlike zi_debit_note)
             address                 TYPE string,
             email                   TYPE string,
             gstin_no                TYPE string,
             credit_note_no          TYPE string,
             credit_note_date        TYPE string,
             place_of_supply         TYPE string,

             " SubformHeader2 - customer / counterparty
             charge_basis            TYPE string,
             gstn_invoice_date       TYPE string,
             bill_to_address         TYPE string,
             ship_to_address         TYPE string,
             state_name1             TYPE string,
             state_code1             TYPE string,
             gstin_no1               TYPE string,
             state_name2             TYPE string,
             state_code2             TYPE string,
             gstin_no2               TYPE string,
             hsn_no                  TYPE string,

             " Footer
             remark2                 TYPE string,
             tax_invoice_words       TYPE string,
             invoice_amount_in_words TYPE string,
             remark1                 TYPE string,
             invoice_amount          TYPE p LENGTH 13 DECIMALS 2,
             issue_reason            TYPE string,
             serial_no               TYPE string,
             invoice_date            TYPE string,
             party_bill_no           TYPE string,
             party_bill_date         TYPE string,
             tax_value               TYPE p LENGTH 13 DECIMALS 2,
             cgst_amount             TYPE p LENGTH 13 DECIMALS 2,
             sgst_amount             TYPE p LENGTH 13 DECIMALS 2,

             items                   TYPE tt_items,
           END OF ty_document,
           tt_documents TYPE STANDARD TABLE OF ty_document WITH EMPTY KEY.

  PRIVATE SECTION.
    CONSTANTS: gc_form_name TYPE string VALUE 'CreditNote'. " <-- confirm exact template name in zdt_form_temp

    METHODS:
      fetch_credit_note_data
        IMPORTING it_keys        TYPE tt_keys
        RETURNING VALUE(rt_data) TYPE tt_documents,

      build_xml
        IMPORTING it_data       TYPE tt_documents
        RETURNING VALUE(rv_xml) TYPE string,

      escape_xml_value
        IMPORTING iv_value        TYPE string
        RETURNING VALUE(rv_value) TYPE string,

      format_date
        IMPORTING iv_date        TYPE dats
        RETURNING VALUE(rv_date) TYPE string,

      set_error_response
        IMPORTING iv_message  TYPE string
                  iv_code     TYPE i DEFAULT 400
                  io_response TYPE REF TO if_web_http_response.
ENDCLASS.



CLASS ZCL_CREDIT_CUSTOMER IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lt_keys       TYPE tt_keys,
          lt_data       TYPE tt_documents,
          lv_xml        TYPE string,
          lv_pdf_base64 TYPE string.

    TRY.
        /ui2/cl_json=>deserialize(
          EXPORTING json        = request->get_text( )
                    pretty_name = /ui2/cl_json=>pretty_mode-camel_case
          CHANGING  data        = lt_keys ).

        IF lt_keys IS INITIAL.
          set_error_response( iv_message = 'No documents selected' io_response = response ).
          RETURN.
        ENDIF.

        lt_data = fetch_credit_note_data( lt_keys ).

        IF lt_data IS INITIAL.
          set_error_response( iv_message = 'No data found for the selected keys' io_response = response ).
          RETURN.
        ENDIF.

        lv_xml = build_xml( lt_data ).

        " zcl_adobe_generate returns a BASE64 STRING already - do not re-encode
*        lv_pdf_base64 = zcl_adobe_generate=>generate_pdf(
*                           iv_form_name = gc_form_name
*                           iv_xml       = lv_xml ).

        zcl_adobe_generate=>generate_pdf(
            EXPORTING iv_form_name  = gc_form_name
                      iv_xml        = lv_xml
            IMPORTING ev_status     = DATA(lv_status)
                      ev_pdf_base64 = lv_pdf_base64
                      ev_pdf_error  = DATA(lv_pdf_error) ).

        IF lv_pdf_base64 CS 'ERROR'.
          set_error_response( iv_message = lv_pdf_base64 iv_code = 500 io_response = response ).
          RETURN.
        ENDIF.

        response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        response->set_text( |\{ "pdf": "{ lv_pdf_base64 }" \}| ).
        response->set_status( i_code = 200 i_reason = 'OK' ).

      CATCH cx_root INTO DATA(lx_error).
        set_error_response( iv_message = lx_error->get_text( ) iv_code = 500 io_response = response ).
    ENDTRY.

  ENDMETHOD.


  METHOD fetch_credit_note_data.

    DATA: lt_raw TYPE STANDARD TABLE OF zi_credit_note WITH EMPTY KEY.

    LOOP AT it_keys INTO DATA(ls_key).
      SELECT SINGLE * FROM zi_credit_note
        WHERE companycode            = @ls_key-company_code
          AND accountingdocument     = @ls_key-accounting_document
          AND fiscalyear             = @ls_key-fiscal_year
          AND accountingdocumentitem = @ls_key-accounting_document_item
        INTO @DATA(ls_row).
      IF sy-subrc = 0.
        APPEND ls_row TO lt_raw.
      ENDIF.
    ENDLOOP.

    IF lt_raw IS INITIAL.
      RETURN.
    ENDIF.

    SORT lt_raw BY companycode accountingdocument fiscalyear accountingdocumentitem.

    DATA: lv_last_company TYPE bukrs,
          lv_last_doc     TYPE belnr_d,
          lv_last_year    TYPE gjahr,
          lv_first        TYPE abap_bool VALUE abap_true,
          lv_srno         TYPE i.

    DATA(ls_doc) = VALUE ty_document( ).

    LOOP AT lt_raw INTO ls_row.

      IF lv_first = abap_true
         OR ls_row-companycode        <> lv_last_company
         OR ls_row-accountingdocument <> lv_last_doc
         OR ls_row-fiscalyear         <> lv_last_year.

        IF lv_first = abap_false.
          APPEND ls_doc TO rt_data.
        ENDIF.

        CLEAR ls_doc.
        lv_srno = 0.

        " --- SubformHeader1: own company - sourced directly off the CDS this time ---
        ls_doc-address          = ls_row-companyaddress.
        ls_doc-email             = ls_row-companyemail.
        ls_doc-gstin_no          = ls_row-companygstin.
        ls_doc-credit_note_no    = ls_row-accountingdocument.
        ls_doc-credit_note_date  = format_date( ls_row-documentdate ).
        ls_doc-place_of_supply   = ls_row-in_gstplaceofsupply.  " dedicated field, more accurate than Region

        " --- SubformHeader2: customer / counterparty ---
        ls_doc-charge_basis      = ls_row-accountingdocumenttype.
        ls_doc-gstn_invoice_date = format_date( ls_row-postingdate ).
        ls_doc-bill_to_address   = |{ ls_row-customername }\n{ ls_row-streetname }, { ls_row-cityname }, { ls_row-postalcode }|.
        ls_doc-ship_to_address   = ls_doc-bill_to_address.
        ls_doc-state_name1       = ls_row-region.
        ls_doc-state_code1       = ls_row-region.
        ls_doc-gstin_no1         = ls_row-taxnumber3.
        ls_doc-state_name2       = ''.
        ls_doc-state_code2       = ''.
        ls_doc-gstin_no2         = ls_row-companygstin.
        ls_doc-hsn_no            = ls_row-in_hsnorsaccode.

        " --- Footer: no CGST/SGST split or free-text remark fields exist on the CDS,
        "     TaxValue is populated from TaxAmountInCoCodeCrcy; CGST/SGST left as
        "     placeholders pending a tax-split source - flag for mapping review ---
        ls_doc-remark2                 = ''.
        ls_doc-tax_invoice_words       = ''.
        ls_doc-invoice_amount_in_words = ''.
        ls_doc-remark1                 = ls_row-documentitemtext.
        ls_doc-invoice_amount          = 0.
        ls_doc-issue_reason            = ls_row-documentitemtext.
        ls_doc-serial_no               = ls_row-documentreferenceid.
        ls_doc-invoice_date            = format_date( ls_row-postingdate ).
        ls_doc-party_bill_no           = ls_row-originalreferencedocument.
        ls_doc-party_bill_date         = format_date( ls_row-postingdate ).
        ls_doc-tax_value               = ls_row-taxamountincocodecrcy.
        ls_doc-cgst_amount             = 0.
        ls_doc-sgst_amount             = 0.

        lv_last_company = ls_row-companycode.
        lv_last_doc     = ls_row-accountingdocument.
        lv_last_year    = ls_row-fiscalyear.
        lv_first        = abap_false.
      ENDIF.

      lv_srno += 1.

      " No dedicated product-description field on zi_credit_note (unlike zi_debit_note's
      " ProductDescription) - falling back to the item text; Rate has no NetPriceAmount
      " field either, so it's derived from amount / quantity same as the debit note logic.
      APPEND VALUE ty_item(
        sr_no          = |{ lv_srno }|
        product_name   = ls_row-documentitemtext
        quantity       = ls_row-quantity
        qty_code       = ls_row-baseunit
        rate           = COND #( WHEN ls_row-quantity <> 0
                                    THEN ls_row-amountincompanycodecurrency / ls_row-quantity
                                    ELSE ls_row-amountincompanycodecurrency )
        discount       = 0
        product_amount = ls_row-amountincompanycodecurrency
      ) TO ls_doc-items.

      ls_doc-invoice_amount = ls_doc-invoice_amount + ls_row-amountincompanycodecurrency.

    ENDLOOP.

    IF lv_first = abap_false.
      APPEND ls_doc TO rt_data.
    ENDIF.

  ENDMETHOD.


  METHOD format_date.
    IF iv_date IS INITIAL.
      rv_date = ''.
      RETURN.
    ENDIF.
    rv_date = |{ iv_date+6(2) }.{ iv_date+4(2) }.{ iv_date(4) }|.  " DD.MM.YYYY
  ENDMETHOD.


  METHOD escape_xml_value.
    rv_value = iv_value.
    REPLACE ALL OCCURRENCES OF '<' IN rv_value WITH '&lt;'.
    REPLACE ALL OCCURRENCES OF '>' IN rv_value WITH '&gt;'.
    REPLACE ALL OCCURRENCES OF '"' IN rv_value WITH '&quot;'.
  ENDMETHOD.


  METHOD build_xml.

    " NOTE: same single-document-per-call limitation as zcl_debit_customer -
    " zcl_adobe_generate=>generate_pdf renders one document per call, so this
    " builds XML for the FIRST document only (root CreditNoteData is singular
    " per the XDP, not a repeating collection). Loop the caller if you need
    " to print multiple credit notes in one request.

    DATA(ls_doc) = it_data[ 1 ].

    DATA(lv_xml) = |<?xml version="1.0" encoding="UTF-8"?>\n|.
    lv_xml = lv_xml && |<CreditNoteData>\n|.

    lv_xml = lv_xml && |<SubformHeader1>\n|.
    lv_xml = lv_xml && |<Address>{ escape_xml_value( ls_doc-address ) }</Address>\n|.
    lv_xml = lv_xml && |<Email>{ escape_xml_value( ls_doc-email ) }</Email>\n|.
    lv_xml = lv_xml && |<GSTINNo>{ escape_xml_value( ls_doc-gstin_no ) }</GSTINNo>\n|.
    lv_xml = lv_xml && |<CreditNoteNo>{ escape_xml_value( ls_doc-credit_note_no ) }</CreditNoteNo>\n|.
    lv_xml = lv_xml && |<CreditNoteDate>{ escape_xml_value( ls_doc-credit_note_date ) }</CreditNoteDate>\n|.
    lv_xml = lv_xml && |<PlaceOfSupply>{ escape_xml_value( ls_doc-place_of_supply ) }</PlaceOfSupply>\n|.
    lv_xml = lv_xml && |</SubformHeader1>\n|.

    lv_xml = lv_xml && |<SubformHeader2>\n|.
    lv_xml = lv_xml && |<ChargeBasis>{ escape_xml_value( ls_doc-charge_basis ) }</ChargeBasis>\n|.
    lv_xml = lv_xml && |<GSTNInvoiceDate>{ escape_xml_value( ls_doc-gstn_invoice_date ) }</GSTNInvoiceDate>\n|.
    lv_xml = lv_xml && |<BillToAddress>{ escape_xml_value( ls_doc-bill_to_address ) }</BillToAddress>\n|.
    lv_xml = lv_xml && |<ShipToAddress>{ escape_xml_value( ls_doc-ship_to_address ) }</ShipToAddress>\n|.
    lv_xml = lv_xml && |<StateName1>{ escape_xml_value( ls_doc-state_name1 ) }</StateName1>\n|.
    lv_xml = lv_xml && |<StateCode1>{ escape_xml_value( ls_doc-state_code1 ) }</StateCode1>\n|.
    lv_xml = lv_xml && |<GSTINNo1>{ escape_xml_value( ls_doc-gstin_no1 ) }</GSTINNo1>\n|.
    lv_xml = lv_xml && |<StateName2>{ escape_xml_value( ls_doc-state_name2 ) }</StateName2>\n|.
    lv_xml = lv_xml && |<StateCode2>{ escape_xml_value( ls_doc-state_code2 ) }</StateCode2>\n|.
    lv_xml = lv_xml && |<GSTINNo2>{ escape_xml_value( ls_doc-gstin_no2 ) }</GSTINNo2>\n|.
    lv_xml = lv_xml && |<HSNNo>{ escape_xml_value( ls_doc-hsn_no ) }</HSNNo>\n|.
    lv_xml = lv_xml && |</SubformHeader2>\n|.

    lv_xml = lv_xml && |<Table1>\n|.
    LOOP AT ls_doc-items INTO DATA(ls_item).
      lv_xml = lv_xml && |<Row1>\n|.
      lv_xml = lv_xml && |<SrNo>{ escape_xml_value( ls_item-sr_no ) }</SrNo>\n|.
      lv_xml = lv_xml && |<ProductName>{ escape_xml_value( ls_item-product_name ) }</ProductName>\n|.
      lv_xml = lv_xml && |<Quantity>{ ls_item-quantity }</Quantity>\n|.
      lv_xml = lv_xml && |<QtyCode>{ escape_xml_value( ls_item-qty_code ) }</QtyCode>\n|.
      lv_xml = lv_xml && |<Rate>{ ls_item-rate }</Rate>\n|.
      lv_xml = lv_xml && |<Discount>{ ls_item-discount }</Discount>\n|.
      lv_xml = lv_xml && |<ProductAmount>{ ls_item-product_amount }</ProductAmount>\n|.
      lv_xml = lv_xml && |</Row1>\n|.
    ENDLOOP.
    lv_xml = lv_xml && |</Table1>\n|.

    lv_xml = lv_xml && |<Footer>\n|.
    lv_xml = lv_xml && |<Remark2>{ escape_xml_value( ls_doc-remark2 ) }</Remark2>\n|.
    lv_xml = lv_xml && |<TaxInvoiceWords>{ escape_xml_value( ls_doc-tax_invoice_words ) }</TaxInvoiceWords>\n|.
    lv_xml = lv_xml && |<InvoiceAmountInWords>{ escape_xml_value( ls_doc-invoice_amount_in_words ) }</InvoiceAmountInWords>\n|.
    lv_xml = lv_xml && |<Remark1>{ escape_xml_value( ls_doc-remark1 ) }</Remark1>\n|.
    lv_xml = lv_xml && |<InvoiceAmount>{ ls_doc-invoice_amount }</InvoiceAmount>\n|.
    lv_xml = lv_xml && |<IssueReason>{ escape_xml_value( ls_doc-issue_reason ) }</IssueReason>\n|.
    lv_xml = lv_xml && |<SerialNo>{ escape_xml_value( ls_doc-serial_no ) }</SerialNo>\n|.
    lv_xml = lv_xml && |<InvoiceDate>{ escape_xml_value( ls_doc-invoice_date ) }</InvoiceDate>\n|.
    lv_xml = lv_xml && |<PartyBillNo>{ escape_xml_value( ls_doc-party_bill_no ) }</PartyBillNo>\n|.
    lv_xml = lv_xml && |<PartyBillDate>{ escape_xml_value( ls_doc-party_bill_date ) }</PartyBillDate>\n|.
    lv_xml = lv_xml && |<TaxValue>{ ls_doc-tax_value }</TaxValue>\n|.
    lv_xml = lv_xml && |<CGSTAmount>{ ls_doc-cgst_amount }</CGSTAmount>\n|.
    lv_xml = lv_xml && |<SGSTAmount>{ ls_doc-sgst_amount }</SGSTAmount>\n|.
    lv_xml = lv_xml && |</Footer>\n|.

    lv_xml = lv_xml && |</CreditNoteData>|.

    rv_xml = lv_xml.

  ENDMETHOD.


  METHOD set_error_response.
    io_response->set_status( i_code = iv_code i_reason = 'Error' ).
    io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
    io_response->set_text( |\{ "error": "{ iv_message }" \}| ).
  ENDMETHOD.
ENDCLASS.
