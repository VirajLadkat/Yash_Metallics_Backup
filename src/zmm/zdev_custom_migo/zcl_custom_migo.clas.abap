*CLASS zcl_custom_migo DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension .
*
*    TYPES: BEGIN OF ty_matdoc_item,
*             plant                      TYPE string,
*             materialdocumentline       TYPE string,
*             goodsmovementtype          TYPE string,
*             purchaseorder              TYPE string,
*             purchaseorderitem          TYPE string,
*             entryunit                  TYPE string,
*             quantityinentryunit        TYPE string,
*             goodsmovementrefdoctype    TYPE string,
*             supplier                   TYPE string,
*             storagelocation            TYPE string,
*             materialdocumentitemtext   TYPE string,
*             goodsrecipientname         TYPE string,
*             delivery                   TYPE string,
*             deliveryitem               TYPE string,
*             yy1_gateentrynumber_mmi    TYPE string,
*             yy1_dcnumber_mmi           TYPE string,
*             transporternumber          TYPE string,
*             yy1_transportername_mmi    TYPE string,
*             yy1_totalgrnamount_mmi     TYPE string,
*             yy1_supplierinvoiceam2_mmi TYPE string,
*             yy1_totalsuppinvamt_mmi    TYPE string,
*             yy1_freightcharges_mmi     TYPE string,
*             yy1_ewaybillnumber_mmi     TYPE string,
*             yy1_ewaybilldate_mmi       TYPE string,
*             yy1_einvoicenumber_mmi     TYPE string,
*             yy1_einvoicedate_mmi       TYPE string,
*             yy1_totalamount_mmi        TYPE string,
*             yy1_shotquantity_mmi       TYPE string,
*             yy1_weightslip_mmi         TYPE string,
*             yy1_castingrejection_mmi   TYPE string,
*             yy1_machinerejection_mmi   TYPE string,
*             yy1_asitisreturn_mmi       TYPE string,
*             purchaseordertype          TYPE string,
*             yy1_weightslipweight_mmi   TYPE string,
*             yy1_transporter_mmi        TYPE string,
*             yy1_transportpaidbyus_mmi  TYPE string,
*
*           END OF ty_matdoc_item.
*
*    TYPES tt_matdoc_item TYPE STANDARD TABLE OF ty_matdoc_item
*      WITH NON-UNIQUE KEY plant materialdocumentline purchaseorder purchaseorderitem.
*
*    TYPES: BEGIN OF ty_matdoc_header,
*             documentdate               TYPE string,
*             postingdate                TYPE string,
*             goodsmovementcode          TYPE string,
*             materialdocumentheadertext TYPE string,
*             referencedocument          TYPE string,
*             to_materialdocumentitem    TYPE tt_matdoc_item,
*           END OF ty_matdoc_header.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*
*    " Maps the %cid we assign to each created item back to its identifying info.
*    TYPES: BEGIN OF ty_cid_map,
*             cid               TYPE string,
*             item_no           TYPE i,
*             materialdocline   TYPE string,
*             purchaseorder     TYPE string,
*             purchaseorderitem TYPE string,
*             gateentrynumber   TYPE string,
*           END OF ty_cid_map.
*    TYPES tt_cid_map TYPE HASHED TABLE OF ty_cid_map WITH UNIQUE KEY cid.
*
*    " Formats a "which item" prefix for an error line.
*    METHODS format_item_prefix
*      IMPORTING
*        iv_item_no       TYPE i
*        iv_po            TYPE string
*        iv_poitem        TYPE string
*        iv_ge            TYPE string
*      RETURNING
*        VALUE(rv_prefix) TYPE string.
*
*
*
*ENDCLASS.
*
*
*
*CLASS ZCL_CUSTOM_MIGO IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA: lv_error_msg     TYPE string,
*          lv_pir_number    TYPE string,
*          lv_msg_text      TYPE string,
*          lv_formatted_msg TYPE string,
*          lv_item_prefix   TYPE string.
*
*    " cid -> item identification, filled while building the deep-create items
*    DATA lt_cid_map TYPE tt_cid_map.
*
*    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
*    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*
*    DATA(lv_payload) = request->get_text( ).
*
*    DATA: ls_payload TYPE ty_matdoc_header.
*    DATA: lv_timestamp TYPE timestampl.
*    GET TIME STAMP FIELD lv_timestamp.
*    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).
*
*    TRY.
*        TRY.
*            xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
*          CATCH cx_root INTO DATA(lx_root).
*            lv_msg_text = lx_root->get_longtext( ).
*            response->set_status( i_code = 400 ).
*            response->set_text( lv_error_msg ).
*        ENDTRY.
*
*        DATA: lt_header TYPE TABLE FOR CREATE i_materialdocumenttp,
*              lt_item   TYPE TABLE FOR CREATE i_materialdocumenttp\_materialdocumentitem.
*
*        DATA: ls_header LIKE LINE OF lt_header,
*              ls_item   LIKE LINE OF lt_item,
*              ls_target LIKE LINE OF ls_item-%target.
*
*        " header
*        CLEAR ls_header.
*        ls_header-%cid                                = 'My%CID_1'.
*        ls_header-goodsmovementcode                   = ls_payload-goodsmovementcode.
*        ls_header-postingdate                         = ls_payload-postingdate.
*        ls_header-documentdate                        = ls_payload-documentdate.
*        ls_header-materialdocumentheadertext          = ls_payload-materialdocumentheadertext.
*        ls_header-referencedocument                   = ls_payload-referencedocument.
*        ls_header-%control-goodsmovementcode          = cl_abap_behv=>flag_changed.
*        ls_header-%control-postingdate                = cl_abap_behv=>flag_changed.
*        ls_header-%control-documentdate               = cl_abap_behv=>flag_changed.
*        ls_header-%control-materialdocumentheadertext = cl_abap_behv=>flag_changed.
*        ls_header-%control-referencedocument          = cl_abap_behv=>flag_changed.
*        APPEND ls_header TO lt_header.
*
*        " items - deep create
*        CLEAR ls_item.
*        ls_item-%cid_ref = 'My%CID_1'.
*
*        DATA(lv_index) = 0.
*        LOOP AT ls_payload-to_materialdocumentitem INTO DATA(ls_matdoc_item).
*          lv_index += 1.
*
*          CLEAR ls_target.
*          ls_target-%cid                                = |My%CID_{ lv_index }_001|.
*          ls_target-plant                               = ls_matdoc_item-plant.
*          ls_target-goodsmovementtype                   = ls_matdoc_item-goodsmovementtype.
*          ls_target-purchaseorder                       = |{ ls_matdoc_item-purchaseorder ALPHA = IN }|.
*          ls_target-purchaseorderitem                   = ls_matdoc_item-purchaseorderitem.
*          ls_target-entryunit                           = ls_matdoc_item-entryunit.
*          ls_target-quantityinentryunit                 = CONV menge_d( ls_matdoc_item-quantityinentryunit ).
*          ls_target-goodsmovementrefdoctype             = ls_matdoc_item-goodsmovementrefdoctype.
*          ls_target-supplier                            = |{ ls_matdoc_item-supplier ALPHA = IN }|.
*          ls_target-storagelocation                     = ls_matdoc_item-storagelocation.
*          ls_target-materialdocumentitemtext            = ls_matdoc_item-materialdocumentitemtext.
*          ls_target-goodsrecipientname                  = ls_matdoc_item-goodsrecipientname.
*          ls_target-deliverydocument                    = ls_matdoc_item-delivery.
*          ls_target-deliverydocumentitem                = ls_matdoc_item-deliveryitem.
*
*          " custom YY1 fields
*          ls_target-yy1_gateentrynumber_mmi             = ls_matdoc_item-yy1_gateentrynumber_mmi.
*          ls_target-yy1_dcnumber_mmi                    = ls_matdoc_item-yy1_dcnumber_mmi.
*          ls_target-yy1_transportername_mmi             = ls_matdoc_item-yy1_transportername_mmi.
*          ls_target-yy1_totalgrnamount_mmi              = ls_matdoc_item-yy1_totalgrnamount_mmi.
*          ls_target-yy1_supplierinvoice_mmi             = ls_payload-referencedocument.
*          ls_target-yy1_supplierinvoiceamo_mmi          = ls_matdoc_item-yy1_supplierinvoiceam2_mmi.
*          ls_target-yy1_totalsuppinvamt_mmi             = ls_matdoc_item-yy1_totalsuppinvamt_mmi.
*          ls_target-yy1_freightcharges_mmi              = ls_matdoc_item-yy1_freightcharges_mmi.
*          ls_target-yy1_ewaybillnumber_mmi              = ls_matdoc_item-yy1_ewaybillnumber_mmi.
*          ls_target-yy1_ewaybilldate_mmi                = ls_matdoc_item-yy1_ewaybilldate_mmi.
*          ls_target-yy1_einvoicenumber_mmi              = ls_matdoc_item-yy1_einvoicenumber_mmi.
*          ls_target-yy1_einvoicedate_mmi                = ls_matdoc_item-yy1_einvoicedate_mmi.
*          ls_target-yy1_totalamount_mmi                 = ls_matdoc_item-yy1_totalamount_mmi.
*          ls_target-yy1_shortquantity_mmi               = ls_matdoc_item-yy1_shotquantity_mmi.
*          ls_target-yy1_weightslip_mmi                  = ls_matdoc_item-yy1_weightslip_mmi.
*          ls_target-yy1_castingrejection_mmi            = ls_matdoc_item-yy1_castingrejection_mmi.
*          ls_target-yy1_machinerejection_mmi            = ls_matdoc_item-yy1_machinerejection_mmi.
*          ls_target-yy1_asitisreturn_mmi                = ls_matdoc_item-yy1_asitisreturn_mmi.
*          ls_target-yy1_weightslipweight_mmi            = ls_matdoc_item-yy1_weightslipweight_mmi.
*          ls_target-yy1_transporter_mmi                 = ls_matdoc_item-yy1_transporter_mmi.
*          ls_target-yy1_transportpaidbyus_mmi           = ls_matdoc_item-yy1_transportpaidbyus_mmi.
*
*          ls_target-%control-plant                      = cl_abap_behv=>flag_changed.
*          ls_target-%control-goodsmovementtype          = cl_abap_behv=>flag_changed.
*          ls_target-%control-purchaseorder              = cl_abap_behv=>flag_changed.
*          ls_target-%control-purchaseorderitem          = cl_abap_behv=>flag_changed.
*          ls_target-%control-entryunit                  = cl_abap_behv=>flag_changed.
*          ls_target-%control-quantityinentryunit        = cl_abap_behv=>flag_changed.
*          ls_target-%control-goodsmovementrefdoctype    = cl_abap_behv=>flag_changed.
*          ls_target-%control-supplier                   = cl_abap_behv=>flag_changed.
*          ls_target-%control-storagelocation            = cl_abap_behv=>flag_changed.
*          ls_target-%control-materialdocumentitemtext   = cl_abap_behv=>flag_changed.
*          ls_target-%control-goodsrecipientname         = cl_abap_behv=>flag_changed.
*          ls_target-%control-deliverydocument           = cl_abap_behv=>flag_changed.
*          ls_target-%control-deliverydocumentitem       = cl_abap_behv=>flag_changed.
*
*          ls_target-%control-yy1_gateentrynumber_mmi    = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_dcnumber_mmi           = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_transportername_mmi    = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_totalgrnamount_mmi     = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_supplierinvoice_mmi    = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_supplierinvoiceamo_mmi = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_totalsuppinvamt_mmi    = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_freightcharges_mmi     = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_ewaybillnumber_mmi     = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_ewaybilldate_mmi       = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_einvoicenumber_mmi     = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_einvoicedate_mmi       = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_totalamount_mmi        = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_shortquantity_mmi      = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_weightslip_mmi         = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_castingrejection_mmi   = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_machinerejection_mmi   = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_asitisreturn_mmi       = cl_abap_behv=>flag_changed.
*          ls_target-%control-YY1_Transporter_MMI        = cl_abap_behv=>flag_changed.
*          ls_target-%control-YY1_TransportPaidByUs_MMI  = cl_abap_behv=>flag_changed.
*          ls_target-%control-yy1_weightslipweight_mmi   = cl_abap_behv=>flag_changed.
*
*          APPEND ls_target TO ls_item-%target.
*
*          INSERT VALUE #( cid               = ls_target-%cid
*                          item_no           = lv_index
*                          materialdocline   = ls_matdoc_item-materialdocumentline
*                          purchaseorder     = ls_matdoc_item-purchaseorder
*                          purchaseorderitem = ls_matdoc_item-purchaseorderitem
*                          gateentrynumber   = ls_matdoc_item-yy1_gateentrynumber_mmi )
*                 INTO TABLE lt_cid_map.
*        ENDLOOP.
*
*        APPEND ls_item TO lt_item.
*
*        TRY.
*            MODIFY ENTITIES OF i_materialdocumenttp
*              ENTITY materialdocument
*                CREATE FROM lt_header
*              ENTITY materialdocument
*                CREATE BY \_materialdocumentitem
*                FROM lt_item
*              MAPPED   DATA(ls_create_mapped)
*              FAILED   DATA(ls_create_failed)
*              REPORTED DATA(ls_create_reported).
*          CATCH cx_root INTO lx_root.
*            lv_msg_text = lx_root->get_longtext( ).
*        ENDTRY.
*
*        IF ls_create_failed IS INITIAL.
*        TRY.
*          COMMIT ENTITIES
*           RESPONSE OF i_materialdocumenttp
*           FAILED DATA(commit_failed)
*           REPORTED DATA(commit_reported).
*         " 3) Outer catch at the end of the method
*            CATCH cx_root INTO lx_root.
*              DATA(lv_exc_class) = cl_abap_typedescr=>describe_by_object_ref( lx_root )->get_relative_name( ).
*              response->set_status( i_code = 500 ).
*              response->set_text( |{ lx_root->get_text( ) } ({ lv_exc_class })| ).
*         ENDTRY.
*
*          IF commit_failed IS INITIAL.
*
*            DATA: lv_recon_warning  TYPE string.
*            DATA: lv_any_recon_done TYPE abap_bool VALUE abap_false.
*
*            " ---------- Reconcile Gate Entry Item quantities against this GRN ----------
*            LOOP AT ls_payload-to_materialdocumentitem INTO DATA(ls_recon_item).
*
*              IF ls_recon_item-yy1_gateentrynumber_mmi IS INITIAL.
*                CONTINUE.
*              ENDIF.
*
*              TRY.
*                  SELECT SINGLE * FROM zdt_gtentry_item
*                    WHERE gateentrynumber = @ls_recon_item-yy1_gateentrynumber_mmi
*                      AND purchaseorder   = @ls_recon_item-purchaseorder
*                      AND poitem          = @ls_recon_item-purchaseorderitem
*                    INTO @DATA(ls_gt_item).
*
*                  IF sy-subrc <> 0.
*                    lv_recon_warning =
*                      |{ lv_recon_warning }No Gate Entry Item found for { ls_recon_item-yy1_gateentrynumber_mmi }/{ ls_recon_item-purchaseorder }/{ ls_recon_item-purchaseorderitem }.{ cl_abap_char_utilities=>newline }|.
*                    CONTINUE.
*                  ENDIF.
*
*                  DATA(lv_now_posted_qty) = CONV decfloat34( ls_recon_item-quantityinentryunit ).
*                  DATA(lv_invoice_qty)    = CONV decfloat34( ls_gt_item-invoicequantity ).
*                  DATA(lv_prev_recvqty)   = CONV decfloat34( ls_gt_item-receivedquantity ).
*
*                  IF lv_now_posted_qty < 0.
*                    lv_now_posted_qty = 0.
*                  ENDIF.
*
*                  IF lv_now_posted_qty = lv_invoice_qty.
*                    CONTINUE.
*                  ENDIF.
*
*                  DATA(lv_delta_release) = lv_invoice_qty - lv_now_posted_qty.
*
*                  " ---- find the row currently acting as the "chain tail" for this PO/Item/Material ----
*                  SELECT gateentrynumber
*                    FROM zdt_gtentry_item
*                    WHERE purchaseorder = @ls_recon_item-purchaseorder
*                      AND poitem        = @ls_recon_item-purchaseorderitem
*                      AND material       = @ls_gt_item-material
*                    ORDER BY createdat DESCENDING
*                    INTO TABLE @DATA(lt_chain_tail)
*                    UP TO 1 ROWS.
*
*                  DATA(lv_latest_ge) = COND #(
*                    WHEN lines( lt_chain_tail ) > 0 THEN lt_chain_tail[ 1 ]-gateentrynumber
*                    ELSE ls_recon_item-yy1_gateentrynumber_mmi ). " fallback: only one GE exists so far
*
*                  " ---- push the delta onto whichever row currently holds the pool balance ----
*                  IF lv_delta_release <> 0.
*
*                    SELECT SINGLE balancequantity FROM zdt_gtentry_item
*                      WHERE gateentrynumber = @lv_latest_ge
*                        AND purchaseorder   = @ls_recon_item-purchaseorder
*                        AND poitem          = @ls_recon_item-purchaseorderitem
*                        AND material        = @ls_gt_item-material
*                      INTO @DATA(lv_chain_balance_str).
*
*                    DATA(lv_new_chain_balance) = CONV decfloat34( lv_chain_balance_str ) + lv_delta_release.
*
*                    IF lv_new_chain_balance < 0.
*                      lv_new_chain_balance = 0. " defensive floor
*                    ENDIF.
*
*                    " Update the tail row if it's a DIFFERENT gate entry
*                    IF lv_latest_ge <> ls_recon_item-yy1_gateentrynumber_mmi.
*
*                      UPDATE zdt_gtentry_item
*                        SET balancequantity = @( |{ lv_new_chain_balance }| ),
*                            lastchangedby   = @lv_user,
*                            lastchangedat   = @lv_timestamp
*                        WHERE gateentrynumber = @lv_latest_ge
*                          AND purchaseorder   = @ls_recon_item-purchaseorder
*                          AND poitem          = @ls_recon_item-purchaseorderitem
*                          AND material        = @ls_gt_item-material.
*
*                      ls_gt_item-balancequantity = |{ CONV decfloat34( ls_gt_item-balancequantity ) + lv_delta_release }|.
*
*                    ELSE.
*                      " THIS gate entry is the chain tail: update memory structure directly
*                      ls_gt_item-balancequantity = |{ lv_new_chain_balance }|.
*                    ENDIF.
*                  ENDIF.
*
*                  " ---- update THIS GE line's own audit fields ----
*                  ls_gt_item-receivedquantity   = |{ lv_now_posted_qty }|.
*                  ls_gt_item-lastchangedby      = lv_user.
*                  ls_gt_item-lastchangedat      = lv_timestamp.
*                  ls_gt_item-locallastchangedat = lv_timestamp.
*
*                  MODIFY zdt_gtentry_item FROM @ls_gt_item.
*
*                  IF sy-subrc = 0.
*                    lv_any_recon_done = abap_true.
*                  ELSE.
*                    lv_recon_warning =
*                      |{ lv_recon_warning }Failed to update Gate Entry Item { ls_recon_item-yy1_gateentrynumber_mmi }/{ ls_recon_item-purchaseorder }/{ ls_recon_item-purchaseorderitem }.{ cl_abap_char_utilities=>newline }|.
*                  ENDIF.
*
*                CATCH cx_root INTO DATA(lx_recon).
*                  lv_recon_warning =
*                    |{ lv_recon_warning }Reconciliation error for { ls_recon_item-yy1_gateentrynumber_mmi }/{ ls_recon_item-purchaseorder }/{ ls_recon_item-purchaseorderitem }: { lx_recon->get_text( ) }.{ cl_abap_char_utilities=>newline }|.
*              ENDTRY.
*
*            ENDLOOP.
*
*            LOOP AT commit_reported-materialdocument INTO DATA(ls_suc_header_msg).
*              IF ls_suc_header_msg-%msg IS NOT INITIAL.
*                TRY.
*                    lv_msg_text = ls_suc_header_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root INTO lx_root.
*                    lv_msg_text = lx_root->get_longtext( ).
*                ENDTRY.
*              ENDIF.
*            ENDLOOP.
*
*            IF lv_recon_warning IS NOT INITIAL.
*              lv_msg_text = |{ lv_msg_text }{ cl_abap_char_utilities=>newline }Gate Entry reconciliation warning(s):{ cl_abap_char_utilities=>newline }{ lv_recon_warning }|.
*            ENDIF.
*
*            response->set_status( i_code = 201 ).
*            response->set_text( lv_msg_text ).
*
*          ELSE.
*            LOOP AT commit_reported-materialdocument INTO DATA(ls_header_msg).
*              IF ls_header_msg-%msg IS NOT INITIAL.
*                TRY.
*                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root INTO lx_root.
*                    lv_msg_text = lx_root->get_longtext( ).
*                ENDTRY.
*                lv_error_msg =
*                  |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*              ENDIF.
*            ENDLOOP.
*
*            LOOP AT commit_reported-materialdocumentitem INTO DATA(ls_item_msg).
*              IF ls_item_msg-%msg IS NOT INITIAL.
*                TRY.
*                    lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root INTO lx_root.
*                    lv_msg_text = lx_root->get_longtext( ).
*                ENDTRY.
*
*                " Resolve item: reported %pid -> mapped %cid -> cid map
*                lv_item_prefix = 'Item'.
*                READ TABLE ls_create_mapped-materialdocumentitem INTO DATA(ls_map_line)
*                     WITH KEY %pid = ls_item_msg-%pid.
*                IF sy-subrc = 0.
*                  READ TABLE lt_cid_map INTO DATA(ls_cid_e)
*                       WITH KEY cid = CONV string( ls_map_line-%cid ).
*                  IF sy-subrc = 0.
*                    lv_item_prefix = format_item_prefix(
*                                       iv_item_no = ls_cid_e-item_no
*                                       iv_po      = ls_cid_e-purchaseorder
*                                       iv_poitem  = ls_cid_e-purchaseorderitem
*                                       iv_ge      = ls_cid_e-gateentrynumber ).
*                  ENDIF.
*                ENDIF.
*
*                lv_error_msg =
*                  |{ lv_error_msg }{ lv_item_prefix } Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*              ENDIF.
*            ENDLOOP.
*
*            response->set_status( i_code = 500 ).
*            response->set_text( lv_error_msg ).
*          ENDIF.
*
*        ELSE.
*          LOOP AT ls_create_reported-materialdocument INTO DATA(ls_mod_header_msg).
*            IF ls_mod_header_msg-%msg IS NOT INITIAL.
*              TRY.
*                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
*                CATCH cx_root INTO lx_root.
*                  lv_msg_text = lx_root->get_longtext( ).
*              ENDTRY.
*              lv_error_msg =
*                |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          LOOP AT ls_create_reported-materialdocumentitem INTO DATA(ls_mod_item_msg).
*            IF ls_mod_item_msg-%msg IS NOT INITIAL.
*              TRY.
*                  lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
*                CATCH cx_root INTO lx_root.
*                  lv_msg_text = lx_root->get_longtext( ).
*              ENDTRY.
*
*              " Create-reported lines carry %cid directly -> look up cid map
*              lv_item_prefix = 'Item'.
*              READ TABLE lt_cid_map INTO DATA(ls_cid_c)
*                   WITH KEY cid = CONV string( ls_mod_item_msg-%cid ).
*              IF sy-subrc = 0.
*                lv_item_prefix = format_item_prefix(
*                                   iv_item_no = ls_cid_c-item_no
*                                   iv_po      = ls_cid_c-purchaseorder
*                                   iv_poitem  = ls_cid_c-purchaseorderitem
*                                   iv_ge      = ls_cid_c-gateentrynumber ).
*              ENDIF.
*
*              lv_error_msg =
*                |{ lv_error_msg }{ lv_item_prefix } Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          response->set_status( i_code = 500 ).
*          response->set_text( lv_error_msg ).
*        ENDIF.
*
*      CATCH cx_root INTO lx_root.
*        lv_msg_text = lx_root->get_longtext( ).
*        response->set_status( i_code = 500 ).
*        response->set_text( lv_error_msg ).
*
*    ENDTRY.
*
*  ENDMETHOD.
*
*
*  METHOD format_item_prefix.
*    rv_prefix = |Item { iv_item_no }|.
*    IF iv_po IS NOT INITIAL OR iv_poitem IS NOT INITIAL.
*      rv_prefix = |{ rv_prefix } (PO { iv_po } / Item { iv_poitem })|.
*    ENDIF.
*    IF iv_ge IS NOT INITIAL.
*      rv_prefix = |{ rv_prefix } [GE { iv_ge }]|.
*    ENDIF.
*  ENDMETHOD.
*
*
*
*ENDCLASS.


CLASS zcl_custom_migo DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_matdoc_item,
             plant                      TYPE string,
             materialdocumentline       TYPE string,
             goodsmovementtype          TYPE string,
             purchaseorder              TYPE string,
             purchaseorderitem          TYPE string,
             entryunit                  TYPE string,
             quantityinentryunit        TYPE string,
             goodsmovementrefdoctype    TYPE string,
             supplier                   TYPE string,
             storagelocation            TYPE string,
             materialdocumentitemtext   TYPE string,
             goodsrecipientname         TYPE string,
             delivery                   TYPE string,
             deliveryitem               TYPE string,
             yy1_gateentrynumber_mmi    TYPE string,
             yy1_dcnumber_mmi           TYPE string,
             transporternumber          TYPE string,
             yy1_transportername_mmi    TYPE string,
             yy1_totalgrnamount_mmi     TYPE string,
             yy1_supplierinvoiceam2_mmi TYPE string,
             yy1_totalsuppinvamt_mmi    TYPE string,
             yy1_freightcharges_mmi     TYPE string,
             yy1_ewaybillnumber_mmi     TYPE string,
             yy1_ewaybilldate_mmi       TYPE string,
             yy1_einvoicenumber_mmi     TYPE string,
             yy1_einvoicedate_mmi       TYPE string,
             yy1_totalamount_mmi        TYPE string,
             yy1_shotquantity_mmi       TYPE string,
             yy1_weightslip_mmi         TYPE string,
             yy1_castingrejection_mmi   TYPE string,
             yy1_machinerejection_mmi   TYPE string,
             yy1_asitisreturn_mmi       TYPE string,
             purchaseordertype          TYPE string,
             yy1_weightslipweight_mmi   TYPE string,
             yy1_transporter_mmi        TYPE string,
             yy1_transportpaidbyus_mmi  TYPE string,
           END OF ty_matdoc_item.

    TYPES tt_matdoc_item TYPE STANDARD TABLE OF ty_matdoc_item
      WITH NON-UNIQUE KEY plant materialdocumentline purchaseorder purchaseorderitem.

    TYPES: BEGIN OF ty_matdoc_header,
             documentdate               TYPE string,
             postingdate                TYPE string,
             goodsmovementcode          TYPE string,
             materialdocumentheadertext TYPE string,
             referencedocument          TYPE string,
             to_materialdocumentitem    TYPE tt_matdoc_item,
           END OF ty_matdoc_header.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES: BEGIN OF ty_cid_map,
             cid               TYPE string,
             item_no           TYPE i,
             materialdocline   TYPE string,
             purchaseorder     TYPE string,
             purchaseorderitem TYPE string,
             gateentrynumber   TYPE string,
           END OF ty_cid_map.
    TYPES tt_cid_map TYPE HASHED TABLE OF ty_cid_map WITH UNIQUE KEY cid.

    METHODS format_item_prefix
      IMPORTING
        iv_item_no       TYPE i
        iv_po            TYPE string
        iv_poitem        TYPE string
        iv_ge            TYPE string
      RETURNING
        VALUE(rv_prefix) TYPE string.

    METHODS get_msg_text
      IMPORTING
        io_msg         TYPE REF TO if_abap_behv_message
      RETURNING
        VALUE(rv_text) TYPE string.

    METHODS get_exc_text
      IMPORTING
        ix_exc         TYPE REF TO cx_root
      RETURNING
        VALUE(rv_text) TYPE string.

    " Pre-checks of the usual posting errors, so we return readable text
    " instead of letting the standard save crash.
    METHODS validate_items
      IMPORTING
        it_items        TYPE tt_matdoc_item
      RETURNING
        VALUE(rv_error) TYPE string.

ENDCLASS.



CLASS ZCL_CUSTOM_MIGO IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg   TYPE string,
          lv_msg_text    TYPE string,
          lv_item_prefix TYPE string,
          lv_nl          TYPE string.

    lv_nl = cl_abap_char_utilities=>newline.

    DATA lt_cid_map TYPE tt_cid_map.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(lv_payload) = request->get_text( ).

    DATA: ls_payload TYPE ty_matdoc_header.
    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    " ---------------- 1) Parse payload ----------------
    TRY.
        xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
      CATCH cx_root INTO DATA(lx_json).
        response->set_status( i_code = 400 ).
        response->set_text( |Invalid JSON payload: { get_exc_text( lx_json ) }| ).
        RETURN.
    ENDTRY.

    IF ls_payload-to_materialdocumentitem IS INITIAL.
      response->set_status( i_code = 400 ).
      response->set_text( |Payload has no items (to_MaterialDocumentItem).| ).
      RETURN.
    ENDIF.

    " Document date is mandatory -> default to posting date
    IF ls_payload-documentdate IS INITIAL.
      ls_payload-documentdate = ls_payload-postingdate.
    ENDIF.

    " ---------------- 2) Pre-validation ----------------
    DATA(lv_val_error) = validate_items( ls_payload-to_materialdocumentitem ).
    IF lv_val_error IS NOT INITIAL.
      response->set_status( i_code = 400 ).
      response->set_text( lv_val_error ).
      RETURN.
    ENDIF.

    TRY.

        DATA: lt_header TYPE TABLE FOR CREATE i_materialdocumenttp,
              lt_item   TYPE TABLE FOR CREATE i_materialdocumenttp\_materialdocumentitem.

        DATA: ls_header LIKE LINE OF lt_header,
              ls_item   LIKE LINE OF lt_item,
              ls_target LIKE LINE OF ls_item-%target.

        " ---------------- 3) Header ----------------
        CLEAR ls_header.
        ls_header-%cid                                = 'My%CID_1'.
        ls_header-goodsmovementcode                   = ls_payload-goodsmovementcode.
        ls_header-postingdate                         = ls_payload-postingdate.
        ls_header-documentdate                        = ls_payload-documentdate.
        ls_header-materialdocumentheadertext          = ls_payload-materialdocumentheadertext.
        ls_header-referencedocument                   = ls_payload-referencedocument.
        ls_header-%control-goodsmovementcode          = cl_abap_behv=>flag_changed.
        ls_header-%control-postingdate                = cl_abap_behv=>flag_changed.
        ls_header-%control-documentdate               = cl_abap_behv=>flag_changed.
        ls_header-%control-materialdocumentheadertext = cl_abap_behv=>flag_changed.
        ls_header-%control-referencedocument          = cl_abap_behv=>flag_changed.
        APPEND ls_header TO lt_header.

        " ---------------- 4) Items - deep create ----------------
        CLEAR ls_item.
        ls_item-%cid_ref = 'My%CID_1'.

        DATA(lv_index) = 0.
        LOOP AT ls_payload-to_materialdocumentitem INTO DATA(ls_matdoc_item).
          lv_index += 1.

          CLEAR ls_target.
          ls_target-%cid                                = |My%CID_{ lv_index }_001|.

          " explicit line number so SAP can map item errors back to this item
          ls_target-materialdocumentline                = CONV mblpo( lv_index ).
          ls_target-%control-materialdocumentline       = cl_abap_behv=>flag_changed.

          ls_target-plant                               = ls_matdoc_item-plant.
          ls_target-goodsmovementtype                   = ls_matdoc_item-goodsmovementtype.
          ls_target-purchaseorder                       = |{ ls_matdoc_item-purchaseorder ALPHA = IN }|.
          ls_target-purchaseorderitem                   = ls_matdoc_item-purchaseorderitem.
          ls_target-entryunit                           = ls_matdoc_item-entryunit.
          ls_target-quantityinentryunit                 = CONV menge_d( ls_matdoc_item-quantityinentryunit ).
          ls_target-goodsmovementrefdoctype             = ls_matdoc_item-goodsmovementrefdoctype.
          ls_target-supplier                            = |{ ls_matdoc_item-supplier ALPHA = IN }|.
          ls_target-storagelocation                     = ls_matdoc_item-storagelocation.
          ls_target-materialdocumentitemtext            = ls_matdoc_item-materialdocumentitemtext.
          ls_target-goodsrecipientname                  = ls_matdoc_item-goodsrecipientname.

          " only pass delivery reference when a delivery really exists
          IF ls_matdoc_item-delivery IS NOT INITIAL.
            ls_target-deliverydocument                  = ls_matdoc_item-delivery.
            ls_target-deliverydocumentitem              = ls_matdoc_item-deliveryitem.
          ENDIF.

          " custom YY1 fields
          ls_target-yy1_gateentrynumber_mmi             = ls_matdoc_item-yy1_gateentrynumber_mmi.
          ls_target-yy1_dcnumber_mmi                    = ls_matdoc_item-yy1_dcnumber_mmi.
          ls_target-yy1_transportername_mmi             = ls_matdoc_item-yy1_transportername_mmi.
          ls_target-yy1_totalgrnamount_mmi              = ls_matdoc_item-yy1_totalgrnamount_mmi.
          ls_target-yy1_supplierinvoice_mmi             = ls_payload-referencedocument.
          ls_target-yy1_supplierinvoiceamo_mmi          = ls_matdoc_item-yy1_supplierinvoiceam2_mmi.
          ls_target-yy1_totalsuppinvamt_mmi             = ls_matdoc_item-yy1_totalsuppinvamt_mmi.
          ls_target-yy1_freightcharges_mmi              = ls_matdoc_item-yy1_freightcharges_mmi.
          ls_target-yy1_ewaybillnumber_mmi              = ls_matdoc_item-yy1_ewaybillnumber_mmi.
          ls_target-yy1_ewaybilldate_mmi                = ls_matdoc_item-yy1_ewaybilldate_mmi.
          ls_target-yy1_einvoicenumber_mmi              = ls_matdoc_item-yy1_einvoicenumber_mmi.
          ls_target-yy1_einvoicedate_mmi                = ls_matdoc_item-yy1_einvoicedate_mmi.
          ls_target-yy1_totalamount_mmi                 = ls_matdoc_item-yy1_totalamount_mmi.
          ls_target-yy1_shortquantity_mmi               = ls_matdoc_item-yy1_shotquantity_mmi.
          ls_target-yy1_weightslip_mmi                  = ls_matdoc_item-yy1_weightslip_mmi.
          ls_target-yy1_castingrejection_mmi            = ls_matdoc_item-yy1_castingrejection_mmi.
          ls_target-yy1_machinerejection_mmi            = ls_matdoc_item-yy1_machinerejection_mmi.
          ls_target-yy1_asitisreturn_mmi                = ls_matdoc_item-yy1_asitisreturn_mmi.
          ls_target-yy1_weightslipweight_mmi            = ls_matdoc_item-yy1_weightslipweight_mmi.
          ls_target-yy1_transporter_mmi                 = ls_matdoc_item-yy1_transporter_mmi.
          ls_target-yy1_transportpaidbyus_mmi           = ls_matdoc_item-yy1_transportpaidbyus_mmi.

          ls_target-%control-plant                      = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementtype          = cl_abap_behv=>flag_changed.
          ls_target-%control-purchaseorder              = cl_abap_behv=>flag_changed.
          ls_target-%control-purchaseorderitem          = cl_abap_behv=>flag_changed.
          ls_target-%control-entryunit                  = cl_abap_behv=>flag_changed.
          ls_target-%control-quantityinentryunit        = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementrefdoctype    = cl_abap_behv=>flag_changed.
          ls_target-%control-supplier                   = cl_abap_behv=>flag_changed.
          ls_target-%control-storagelocation            = cl_abap_behv=>flag_changed.
          ls_target-%control-materialdocumentitemtext   = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsrecipientname         = cl_abap_behv=>flag_changed.
          IF ls_matdoc_item-delivery IS NOT INITIAL.
            ls_target-%control-deliverydocument         = cl_abap_behv=>flag_changed.
            ls_target-%control-deliverydocumentitem     = cl_abap_behv=>flag_changed.
          ENDIF.

          ls_target-%control-yy1_gateentrynumber_mmi    = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_dcnumber_mmi           = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_transportername_mmi    = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_totalgrnamount_mmi     = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_supplierinvoice_mmi    = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_supplierinvoiceamo_mmi = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_totalsuppinvamt_mmi    = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_freightcharges_mmi     = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_ewaybillnumber_mmi     = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_ewaybilldate_mmi       = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_einvoicenumber_mmi     = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_einvoicedate_mmi       = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_totalamount_mmi        = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_shortquantity_mmi      = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_weightslip_mmi         = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_castingrejection_mmi   = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_machinerejection_mmi   = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_asitisreturn_mmi       = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_transporter_mmi        = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_transportpaidbyus_mmi  = cl_abap_behv=>flag_changed.
          ls_target-%control-yy1_weightslipweight_mmi   = cl_abap_behv=>flag_changed.

          APPEND ls_target TO ls_item-%target.

          INSERT VALUE #( cid               = ls_target-%cid
                          item_no           = lv_index
                          materialdocline   = ls_matdoc_item-materialdocumentline
                          purchaseorder     = ls_matdoc_item-purchaseorder
                          purchaseorderitem = ls_matdoc_item-purchaseorderitem
                          gateentrynumber   = ls_matdoc_item-yy1_gateentrynumber_mmi )
                 INTO TABLE lt_cid_map.
        ENDLOOP.

        APPEND ls_item TO lt_item.

        " ---------------- 5) MODIFY ENTITIES ----------------
        MODIFY ENTITIES OF i_materialdocumenttp
          ENTITY materialdocument
            CREATE FROM lt_header
          ENTITY materialdocument
            CREATE BY \_materialdocumentitem
            FROM lt_item
          MAPPED   DATA(ls_create_mapped)
          FAILED   DATA(ls_create_failed)
          REPORTED DATA(ls_create_reported).

        IF ls_create_failed IS NOT INITIAL.

          LOOP AT ls_create_reported-materialdocument INTO DATA(ls_mod_header_msg).
            IF ls_mod_header_msg-%msg IS NOT INITIAL.
              lv_msg_text = get_msg_text( ls_mod_header_msg-%msg ).
              lv_error_msg = |{ lv_error_msg }Header Error:{ lv_nl }{ lv_msg_text }{ lv_nl }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-materialdocumentitem INTO DATA(ls_mod_item_msg).
            IF ls_mod_item_msg-%msg IS NOT INITIAL.
              lv_msg_text = get_msg_text( ls_mod_item_msg-%msg ).

              lv_item_prefix = 'Item'.
              READ TABLE lt_cid_map INTO DATA(ls_cid_c)
                   WITH KEY cid = CONV string( ls_mod_item_msg-%cid ).
              IF sy-subrc = 0.
                lv_item_prefix = format_item_prefix(
                                   iv_item_no = ls_cid_c-item_no
                                   iv_po      = ls_cid_c-purchaseorder
                                   iv_poitem  = ls_cid_c-purchaseorderitem
                                   iv_ge      = ls_cid_c-gateentrynumber ).
              ENDIF.
              lv_error_msg = |{ lv_error_msg }{ lv_item_prefix } Error:{ lv_nl }{ lv_msg_text }{ lv_nl }|.
            ENDIF.
          ENDLOOP.

          IF lv_error_msg IS INITIAL.
            lv_error_msg = |Material document creation failed (no message returned by API). | &&
                           |Header failed: { lines( ls_create_failed-materialdocument ) }, | &&
                           |Item failed: { lines( ls_create_failed-materialdocumentitem ) }|.
          ENDIF.

          ROLLBACK ENTITIES.
          response->set_status( i_code = 500 ).
          response->set_text( lv_error_msg ).
          RETURN.
        ENDIF.

        " ---------------- 6) COMMIT ENTITIES ----------------
        COMMIT ENTITIES
          RESPONSE OF i_materialdocumenttp
          FAILED   DATA(commit_failed)
          REPORTED DATA(commit_reported).

        IF commit_failed IS NOT INITIAL.

          LOOP AT commit_reported-materialdocument INTO DATA(ls_header_msg).
            IF ls_header_msg-%msg IS NOT INITIAL.
              lv_msg_text = get_msg_text( ls_header_msg-%msg ).
              lv_error_msg = |{ lv_error_msg }Header Error:{ lv_nl }{ lv_msg_text }{ lv_nl }|.
            ENDIF.
          ENDLOOP.

          LOOP AT commit_reported-materialdocumentitem INTO DATA(ls_item_msg).
            IF ls_item_msg-%msg IS NOT INITIAL.
              lv_msg_text = get_msg_text( ls_item_msg-%msg ).

              lv_item_prefix = 'Item'.
              READ TABLE ls_create_mapped-materialdocumentitem INTO DATA(ls_map_line)
                   WITH KEY %pid = ls_item_msg-%pid.
              IF sy-subrc = 0.
                READ TABLE lt_cid_map INTO DATA(ls_cid_e)
                     WITH KEY cid = CONV string( ls_map_line-%cid ).
                IF sy-subrc = 0.
                  lv_item_prefix = format_item_prefix(
                                     iv_item_no = ls_cid_e-item_no
                                     iv_po      = ls_cid_e-purchaseorder
                                     iv_poitem  = ls_cid_e-purchaseorderitem
                                     iv_ge      = ls_cid_e-gateentrynumber ).
                ENDIF.
              ENDIF.
              lv_error_msg = |{ lv_error_msg }{ lv_item_prefix } Error:{ lv_nl }{ lv_msg_text }{ lv_nl }|.
            ENDIF.
          ENDLOOP.

          IF lv_error_msg IS INITIAL.
            lv_error_msg = |Commit of material document failed (no message returned by API).|.
          ENDIF.

          response->set_status( i_code = 500 ).
          response->set_text( lv_error_msg ).
          RETURN.
        ENDIF.

        " ---------------- 7) Success message ----------------
        LOOP AT commit_reported-materialdocument INTO DATA(ls_suc_header_msg).
          IF ls_suc_header_msg-%msg IS NOT INITIAL.
            lv_msg_text = get_msg_text( ls_suc_header_msg-%msg ).
          ENDIF.
        ENDLOOP.

        " ---------------- 8) Reconcile Gate Entry Item quantities ----------------
        DATA: lv_recon_warning TYPE string.

        LOOP AT ls_payload-to_materialdocumentitem INTO DATA(ls_recon_item).

          IF ls_recon_item-yy1_gateentrynumber_mmi IS INITIAL.
            CONTINUE.
          ENDIF.

          TRY.
              SELECT SINGLE * FROM zdt_gtentry_item
                WHERE gateentrynumber = @ls_recon_item-yy1_gateentrynumber_mmi
                  AND purchaseorder   = @ls_recon_item-purchaseorder
                  AND poitem          = @ls_recon_item-purchaseorderitem
                INTO @DATA(ls_gt_item).

              IF sy-subrc <> 0.
                lv_recon_warning =
                  |{ lv_recon_warning }No Gate Entry Item found for { ls_recon_item-yy1_gateentrynumber_mmi }/{ ls_recon_item-purchaseorder }/{ ls_recon_item-purchaseorderitem }.{ lv_nl }|.
                CONTINUE.
              ENDIF.

              DATA(lv_now_posted_qty) = CONV decfloat34( ls_recon_item-quantityinentryunit ).
              DATA(lv_invoice_qty)    = CONV decfloat34( ls_gt_item-invoicequantity ).

              IF lv_now_posted_qty < 0.
                lv_now_posted_qty = 0.
              ENDIF.

              IF lv_now_posted_qty = lv_invoice_qty.
                CONTINUE.
              ENDIF.

              DATA(lv_delta_release) = lv_invoice_qty - lv_now_posted_qty.

              SELECT gateentrynumber
                FROM zdt_gtentry_item
                WHERE purchaseorder = @ls_recon_item-purchaseorder
                  AND poitem        = @ls_recon_item-purchaseorderitem
                  AND material      = @ls_gt_item-material
                ORDER BY createdat DESCENDING
                INTO TABLE @DATA(lt_chain_tail)
                UP TO 1 ROWS.

              DATA(lv_latest_ge) = COND #(
                WHEN lines( lt_chain_tail ) > 0 THEN lt_chain_tail[ 1 ]-gateentrynumber
                ELSE ls_recon_item-yy1_gateentrynumber_mmi ).

              IF lv_delta_release <> 0.

                SELECT SINGLE balancequantity FROM zdt_gtentry_item
                  WHERE gateentrynumber = @lv_latest_ge
                    AND purchaseorder   = @ls_recon_item-purchaseorder
                    AND poitem          = @ls_recon_item-purchaseorderitem
                    AND material        = @ls_gt_item-material
                  INTO @DATA(lv_chain_balance_str).

                DATA(lv_new_chain_balance) = CONV decfloat34( lv_chain_balance_str ) + lv_delta_release.

                IF lv_new_chain_balance < 0.
                  lv_new_chain_balance = 0.
                ENDIF.

                IF lv_latest_ge <> ls_recon_item-yy1_gateentrynumber_mmi.

                  UPDATE zdt_gtentry_item
                    SET balancequantity = @( |{ lv_new_chain_balance }| ),
                        lastchangedby   = @lv_user,
                        lastchangedat   = @lv_timestamp
                    WHERE gateentrynumber = @lv_latest_ge
                      AND purchaseorder   = @ls_recon_item-purchaseorder
                      AND poitem          = @ls_recon_item-purchaseorderitem
                      AND material        = @ls_gt_item-material.

                  ls_gt_item-balancequantity = |{ CONV decfloat34( ls_gt_item-balancequantity ) + lv_delta_release }|.

                ELSE.
                  ls_gt_item-balancequantity = |{ lv_new_chain_balance }|.
                ENDIF.
              ENDIF.

              ls_gt_item-receivedquantity   = |{ lv_now_posted_qty }|.
              ls_gt_item-lastchangedby      = lv_user.
              ls_gt_item-lastchangedat      = lv_timestamp.
              ls_gt_item-locallastchangedat = lv_timestamp.

              MODIFY zdt_gtentry_item FROM @ls_gt_item.

              IF sy-subrc <> 0.
                lv_recon_warning =
                  |{ lv_recon_warning }Failed to update Gate Entry Item { ls_recon_item-yy1_gateentrynumber_mmi }/{ ls_recon_item-purchaseorder }/{ ls_recon_item-purchaseorderitem }.{ lv_nl }|.
              ENDIF.

            CATCH cx_root INTO DATA(lx_recon).
              lv_recon_warning =
                |{ lv_recon_warning }Reconciliation error for { ls_recon_item-yy1_gateentrynumber_mmi }/{ ls_recon_item-purchaseorder }/{ ls_recon_item-purchaseorderitem }: { get_exc_text( lx_recon ) }.{ lv_nl }|.
          ENDTRY.

        ENDLOOP.

        IF lv_recon_warning IS NOT INITIAL.
          lv_msg_text = |{ lv_msg_text }{ lv_nl }Gate Entry reconciliation warning(s):{ lv_nl }{ lv_recon_warning }|.
        ENDIF.

        response->set_status( i_code = 201 ).
        response->set_text( lv_msg_text ).

      CATCH cx_root INTO DATA(lx_root).
        DATA(lv_exc_class) = cl_abap_typedescr=>describe_by_object_ref( lx_root )->get_relative_name( ).
        ROLLBACK ENTITIES.
        response->set_status( i_code = 500 ).
        response->set_text( |Unexpected error ({ lv_exc_class }): { get_exc_text( lx_root ) }| ).
    ENDTRY.

  ENDMETHOD.


  METHOD validate_items.

    DATA lv_nl TYPE string.
    lv_nl = cl_abap_char_utilities=>newline.

    DATA lv_po     TYPE i_purchaseorderitemapi01-purchaseorder.
    DATA lv_poitem TYPE i_purchaseorderitemapi01-purchaseorderitem.
    DATA lv_idx    TYPE i.

    LOOP AT it_items INTO DATA(ls_item).
      lv_idx += 1.

      IF ls_item-purchaseorder IS INITIAL OR ls_item-purchaseorderitem IS INITIAL.
        rv_error = |{ rv_error }Item { lv_idx }: PurchaseOrder / PurchaseOrderItem is missing.{ lv_nl }|.
        CONTINUE.
      ENDIF.

      IF ls_item-plant IS INITIAL.
        rv_error = |{ rv_error }Item { lv_idx }: Plant is missing.{ lv_nl }|.
      ENDIF.

      IF ls_item-quantityinentryunit IS INITIAL
         OR CONV decfloat34( ls_item-quantityinentryunit ) <= 0.
        rv_error = |{ rv_error }Item { lv_idx }: Quantity must be greater than zero.{ lv_nl }|.
      ENDIF.

      lv_po     = |{ ls_item-purchaseorder ALPHA = IN }|.
      lv_poitem = ls_item-purchaseorderitem.

      SELECT SINGLE plant, storagelocation, iscompletelydelivered, purchasingdocumentdeletioncode
        FROM i_purchaseorderitemapi01
        WHERE purchaseorder     = @lv_po
          AND purchaseorderitem = @lv_poitem
        INTO @DATA(ls_poi).

      IF sy-subrc <> 0.
        rv_error = |{ rv_error }Item { lv_idx }: PO { ls_item-purchaseorder } / Item { ls_item-purchaseorderitem } does not exist.{ lv_nl }|.
        CONTINUE.
      ENDIF.

      IF ls_poi-purchasingdocumentdeletioncode IS NOT INITIAL.
        rv_error = |{ rv_error }Item { lv_idx }: PO item is deleted or blocked (deletion code { ls_poi-purchasingdocumentdeletioncode }).{ lv_nl }|.
      ENDIF.

      IF ls_poi-iscompletelydelivered = abap_true.
        rv_error = |{ rv_error }Item { lv_idx }: PO item is marked 'Delivery Completed', no more goods receipt is possible.{ lv_nl }|.
      ENDIF.

      IF ls_poi-plant <> ls_item-plant.
        rv_error = |{ rv_error }Item { lv_idx }: Plant { ls_item-plant } does not match PO item plant { ls_poi-plant }.{ lv_nl }|.
      ENDIF.

      IF ls_item-storagelocation IS NOT INITIAL.
        SELECT SINGLE storagelocation
          FROM i_storagelocation
          WHERE plant           = @ls_item-plant
            AND storagelocation = @ls_item-storagelocation
          INTO @DATA(lv_sloc).
        IF sy-subrc <> 0.
          rv_error = |{ rv_error }Item { lv_idx }: Storage location { ls_item-storagelocation } does not exist in plant { ls_item-plant }.{ lv_nl }|.
        ENDIF.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD format_item_prefix.
    rv_prefix = |Item { iv_item_no }|.
    IF iv_po IS NOT INITIAL OR iv_poitem IS NOT INITIAL.
      rv_prefix = |{ rv_prefix } (PO { iv_po } / Item { iv_poitem })|.
    ENDIF.
    IF iv_ge IS NOT INITIAL.
      rv_prefix = |{ rv_prefix } [GE { iv_ge }]|.
    ENDIF.
  ENDMETHOD.


  METHOD get_msg_text.
    TRY.
        rv_text = io_msg->if_message~get_text( ).
      CATCH cx_root.
        TRY.
            rv_text = io_msg->if_message~get_longtext( ).
          CATCH cx_root.
            rv_text = 'Message text could not be read'.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.


  METHOD get_exc_text.
    TRY.
        rv_text = ix_exc->get_text( ).
        IF rv_text IS INITIAL.
          rv_text = ix_exc->get_longtext( ).
        ENDIF.
      CATCH cx_root.
        rv_text = 'Exception text could not be read'.
    ENDTRY.
  ENDMETHOD.

ENDCLASS.
