*CLASS zcl_hs_splitbillingdocument DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*    INTERFACES if_http_service_extension .
*
*    TYPES:
*      BEGIN OF ty_billing_request,
*        delivery_number TYPE string,
*        lot_size        TYPE string,
*      END OF ty_billing_request.
*
*    TYPES:
*      BEGIN OF ty_billing_response,
*        success           TYPE abap_bool,
*        message           TYPE string,
*        billing_documents TYPE TABLE OF string WITH EMPTY KEY,
*      END OF ty_billing_response.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS zcl_hs_splitbillingdocument IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
*    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*    response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
*
*    DATA: wa_req           TYPE ty_billing_request,
*          ls_response      TYPE ty_billing_response,
*          lv_del_num_in    TYPE vbeln_vl,
*          lv_lot_size      TYPE i,
*          lv_error_msg     TYPE string,
*          lv_out_json      TYPE string,
*          lv_success_count TYPE i.
*
*    DATA(body) = request->get_text( ).
*
*    TRY.
*
*        TRY.
*            xco_cp_json=>data->from_string( body )->write_to( REF #( wa_req ) ).
*          CATCH cx_root INTO DATA(lx_parse).
*            response->set_status( i_code = 400 ).
*            ls_response-success = abap_false.
*            ls_response-message = 'JSON Parsing Error: ' && lx_parse->get_longtext( ).
*            response->set_text( xco_cp_json=>data->from_abap( ls_response )->to_string( ) ).
*            RETURN.
*        ENDTRY.
*
*        lv_del_num_in = |{ wa_req-delivery_number ALPHA = IN }|.
*        lv_lot_size   = CONV i( wa_req-lot_size ).
*
*        SELECT deliverydocumentitem, actualdeliveryquantity
*          FROM i_deliverydocumentitem
*          WHERE deliverydocument = @lv_del_num_in
*          INTO TABLE @DATA(lt_del_items).
*
*        IF sy-subrc <> 0.
*          response->set_status( i_code = 404 ).
*          ls_response-success = abap_false.
*          ls_response-message = 'Outbound Delivery ' && wa_req-delivery_number && ' not found or empty.'.
*          response->set_text( xco_cp_json=>data->from_abap( ls_response )->to_string( ) ).
*          RETURN.
*        ENDIF.
*
*        IF lv_lot_size <= 0.
*          response->set_status( i_code = 400 ).
*          ls_response-success = abap_false.
*          ls_response-message = 'Lot size parameters must be greater than 0.'.
*          response->set_text( xco_cp_json=>data->from_abap( ls_response )->to_string( ) ).
*          RETURN.
*        ENDIF.
*
*        " 1. Dynamically calculate the maximum number of invoices needed based on lot size limits
*        DATA lv_total_invoices TYPE i VALUE 0.
*
*        LOOP AT lt_del_items INTO DATA(ls_item_chk).
*          DATA(lv_div) = CONV i( ls_item_chk-actualdeliveryquantity DIV lv_lot_size ).
*          DATA(lv_mod) = CONV i( ls_item_chk-actualdeliveryquantity MOD lv_lot_size ).
*
*          DATA lv_needed TYPE i.
*          IF lv_mod > 0.
*            lv_needed = lv_div + 1.
*          ELSE.
*            lv_needed = lv_div.
*          ENDIF.
*
*          IF lv_needed > lv_total_invoices.
*            lv_total_invoices = lv_needed.
*          ENDIF.
*        ENDLOOP.
*
*        " 2. Process each required document sequentially inside isolated transactional loops
*        DO lv_total_invoices TIMES.
*          DATA(lv_index) = sy-index.
*
*          DATA lt_action_param TYPE TABLE FOR ACTION IMPORT i_billingdocumenttp~createfromsddocument.
*          DATA ls_param_line LIKE LINE OF lt_action_param.
*          CLEAR: lt_action_param, ls_param_line.
*
*          DATA lt_ref_dummy LIKE ls_param_line-%param-_reference.
*          DATA ls_ref_line LIKE LINE OF lt_ref_dummy.
*          DATA lt_invoice_items LIKE ls_ref_line-_item.
*          CLEAR: lt_ref_dummy, ls_ref_line, lt_invoice_items.
*
*          LOOP AT lt_del_items INTO DATA(ls_item).
*            " Calculate the quantity already processed for this specific line item
*            DATA(lv_processed_qty) = ( lv_index - 1 ) * lv_lot_size.
**            DATA(lv_remaining_qty) = ls_item-ActualDeliveryQuantity - lv_processed_qty.
*            DATA lv_remaining_qty LIKE ls_item_chk-actualdeliveryquantity.
*            lv_remaining_qty = ls_item-actualdeliveryquantity - lv_processed_qty.
*            " If there is still quantity left to bill for this item, map it to the current pass
*            IF lv_remaining_qty > 0.
*              DATA lv_current_bill_qty TYPE p LENGTH 8 DECIMALS 3.
*
*              IF lv_remaining_qty > lv_lot_size.
*                lv_current_bill_qty = lv_lot_size.
*              ELSE.
*                lv_current_bill_qty = lv_remaining_qty.
*              ENDIF.
*
*              APPEND VALUE #( sddocumentitem  = ls_item-deliverydocumentitem
*                              billingquantity = lv_current_bill_qty
*                              %control        = VALUE #( sddocumentitem  = '01'
*                                                          billingquantity = '01' ) )
*                TO lt_invoice_items.
*            ENDIF.
*          ENDLOOP.
*
*          " If no line items contain quantities for this iteration, skip the execution loop pass
*          IF lt_invoice_items IS INITIAL.
*            CONTINUE.
*          ENDIF.
*
*          " Build the parameter layout structure
*          ls_param_line-%cid   = |CID_SPLIT_DOC_{ lv_index }|.
*          ls_param_line-%param = VALUE #(
*            _reference = VALUE #( ( sddocument = lv_del_num_in
*                                     %control   = VALUE #( sddocument = '01'
*                                                            _item      = '01' )
*                                     _item      = lt_invoice_items ) )
*            %control   = VALUE #( _reference = '01' ) ).
*
*          INSERT ls_param_line INTO TABLE lt_action_param.
*
*          MODIFY ENTITIES OF i_billingdocumenttp
*            ENTITY billingdocument
*              EXECUTE createfromsddocument
*              FROM lt_action_param
*            MAPPED   DATA(ls_mapped)
*            FAILED   DATA(ls_failed)
*            REPORTED DATA(ls_reported).
*
*          IF ls_failed IS INITIAL.
*
*            COMMIT ENTITIES RESPONSE OF i_billingdocumenttp
*              FAILED   DATA(ls_cmt_failed)
*              REPORTED DATA(ls_cmt_reported).
*
*            IF ls_cmt_failed IS INITIAL.
*
*              lv_success_count = lv_success_count + 1.
*
*              LOOP AT ls_cmt_reported-billingdocument INTO DATA(ls_bill).
*
*                IF ls_bill-billingdocument IS NOT INITIAL.
*                  INSERT CONV string( ls_bill-billingdocument )
*                    INTO TABLE ls_response-billing_documents.
*                ENDIF.
*
*              ENDLOOP.
*
*            ELSE.
*
*              LOOP AT ls_cmt_reported-billingdocument INTO DATA(ls_err).
*
*                IF ls_err-%msg IS BOUND.
*                  lv_error_msg = lv_error_msg &&
*                    ls_err-%msg->if_message~get_text( ) &&
*                    cl_abap_char_utilities=>newline.
*                ENDIF.
*
*              ENDLOOP.
*
*            ENDIF.
*
*          ELSE.
*
*            LOOP AT ls_reported-billingdocument INTO DATA(ls_rep).
*
*              IF ls_rep-%msg IS BOUND.
*                lv_error_msg = lv_error_msg &&
*                  ls_rep-%msg->if_message~get_text( ) &&
*                  cl_abap_char_utilities=>newline.
*              ENDIF.
*
*            ENDLOOP.
*
*          ENDIF.
*
*        ENDDO.
*
*
*        CLEAR ls_response-message.
*
*        IF lv_success_count > 0.
*
*          ls_response-success = abap_true.
*          ls_response-message = 'Successfully generated split billing documents.'.
*          response->set_status( i_code = 201 ).
*
*        ELSE.
*
*          ls_response-success = abap_false.
*
*          IF lv_error_msg IS INITIAL.
*            lv_error_msg = 'Billing document creation failed.'.
*          ENDIF.
*
*          ls_response-message = lv_error_msg.
*          response->set_status( i_code = 500 ).
*
*        ENDIF.
*
*        lv_out_json = xco_cp_json=>data->from_abap( ls_response )->to_string( ).
*        response->set_text( lv_out_json ).
*
*      CATCH cx_root INTO DATA(lx_critical).
*        response->set_status( i_code = 500 ).
*        ls_response-success = abap_false.
*        ls_response-message = 'Critical Core Exception: ' && lx_critical->get_longtext( ).
*        response->set_text( xco_cp_json=>data->from_abap( ls_response )->to_string( ) ).
*
*    ENDTRY.
*
*  ENDMETHOD.
*ENDCLASS.

*
*CLASS zcl_hs_splitbillingdocument DEFINITION
*  PUBLIC
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension.
*
*    TYPES:
*      BEGIN OF ty_billing_request,
*        delivery_number TYPE string,
*        lot_size        TYPE string,
*        billing_date    TYPE string,
*      END OF ty_billing_request.
*
*    TYPES:
*      ty_billing_documents TYPE STANDARD TABLE OF string
*                           WITH EMPTY KEY.
*
*    TYPES:
*      BEGIN OF ty_billing_response,
*        success                  TYPE abap_bool,
*        message                  TYPE string,
*        received_billing_date    TYPE string,
*        requested_billing_date   TYPE string,
*        expected_creation_passes TYPE i,
*        successful_passes        TYPE i,
*        billing_documents        TYPE ty_billing_documents,
*        details                  TYPE string,
*      END OF ty_billing_response.
*
*  PROTECTED SECTION.
*
*  PRIVATE SECTION.
*
*ENDCLASS.
*
*
*CLASS zcl_hs_splitbillingdocument IMPLEMENTATION.
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA:
*      wa_req              TYPE ty_billing_request,
*      ls_response         TYPE ty_billing_response,
*      lv_del_num_in       TYPE vbeln_vl,
*      lv_lot_size         TYPE i,
*      lv_bill_date        TYPE d,
*      lv_saved_date       TYPE d,
*      lv_date_str         TYPE string,
*      lv_error_msg        TYPE string,
*      lv_info_msg         TYPE string,
*      lv_total_invoices   TYPE i,
*      lv_success_count    TYPE i,
*      lv_dates_match      TYPE abap_bool VALUE abap_true,
*      lv_pass_document    TYPE abap_bool,
*      lv_requested_passes TYPE decfloat34,
*      lv_processed_qty    TYPE decfloat34.
*
*    DATA:
*      lt_action_param TYPE TABLE FOR ACTION IMPORT
*                        i_billingdocumenttp~createfromsddocument.
*
*    DATA:
*      ls_param_line LIKE LINE OF lt_action_param.
*
*    DATA:
*      lt_reference LIKE ls_param_line-%param-_reference.
*
*    DATA:
*      ls_ref_line LIKE LINE OF lt_reference.
*
*    DATA:
*      lt_invoice_items LIKE ls_ref_line-_item.
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Origin'
*      i_value = '*' ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Methods'
*      i_value = 'POST, OPTIONS' ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Headers'
*      i_value = 'Content-Type, Authorization, X-CSRF-Token' ).
*
*    response->set_header_field(
*      i_name  = 'Content-Type'
*      i_value = 'application/json' ).
*
*    IF request->get_method( ) = 'OPTIONS'.
*      response->set_status( i_code = 204 ).
*      RETURN.
*    ENDIF.
*
*    IF request->get_method( ) <> 'POST'.
*
*      response->set_status( i_code = 405 ).
*
*      ls_response-success = abap_false.
*      ls_response-message = 'Only POST requests are supported.'.
*
*      response->set_text(
*        xco_cp_json=>data->from_abap(
*          ls_response )->to_string( ) ).
*
*      RETURN.
*
*    ENDIF.
*
*    TRY.
*
*        DATA(lv_body) = request->get_text( ).
*
*        "------------------------------------------------------------
*        " 1. Parse JSON
*        "------------------------------------------------------------
*        TRY.
*
*            xco_cp_json=>data->from_string(
*              lv_body )->write_to( REF #( wa_req ) ).
*
*          CATCH cx_root INTO DATA(lx_parse).
*
*            response->set_status( i_code = 400 ).
*
*            ls_response-success = abap_false.
*            ls_response-message =
*              |JSON parsing error: { lx_parse->get_text( ) }|.
*
*            response->set_text(
*              xco_cp_json=>data->from_abap(
*                ls_response )->to_string( ) ).
*
*            RETURN.
*
*        ENDTRY.
*
*        ls_response-received_billing_date =
*          wa_req-billing_date.
*
*        "------------------------------------------------------------
*        " 2. Validate delivery
*        "------------------------------------------------------------
*        IF wa_req-delivery_number IS INITIAL.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message = 'Delivery number is required.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        lv_del_num_in =
*          |{ wa_req-delivery_number ALPHA = IN }|.
*
*        "------------------------------------------------------------
*        " 3. Validate lot size: positive whole number
*        "------------------------------------------------------------
*        IF wa_req-lot_size IS INITIAL
*           OR wa_req-lot_size CN '0123456789'.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message =
*            'Lot size must be a positive whole number.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        TRY.
*
*            lv_lot_size = CONV i( wa_req-lot_size ).
*
*          CATCH cx_root INTO DATA(lx_lot).
*
*            response->set_status( i_code = 400 ).
*
*            ls_response-success = abap_false.
*            ls_response-message =
*              |Invalid lot size: { lx_lot->get_text( ) }|.
*
*            response->set_text(
*              xco_cp_json=>data->from_abap(
*                ls_response )->to_string( ) ).
*
*            RETURN.
*
*        ENDTRY.
*
*        IF lv_lot_size <= 0.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message =
*            'Lot size must be greater than zero.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        "------------------------------------------------------------
*        " 4. Validate and convert billing date
*        "------------------------------------------------------------
*        IF wa_req-billing_date IS INITIAL.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message = 'Billing date is required.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        lv_date_str = wa_req-billing_date.
*
*        IF strlen( lv_date_str ) = 10.
*
*          IF lv_date_str+4(1) <> '-'
*             OR lv_date_str+7(1) <> '-'.
*
*            response->set_status( i_code = 400 ).
*
*            ls_response-success = abap_false.
*            ls_response-message =
*              'Billing date must be YYYY-MM-DD or YYYYMMDD.'.
*
*            response->set_text(
*              xco_cp_json=>data->from_abap(
*                ls_response )->to_string( ) ).
*
*            RETURN.
*
*          ENDIF.
*
*          lv_date_str = replace(
*            val  = lv_date_str
*            sub  = '-'
*            with = ''
*            occ  = 0 ).
*
*        ENDIF.
*
*        IF strlen( lv_date_str ) <> 8
*           OR lv_date_str CN '0123456789'.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message =
*            'Billing date must be YYYY-MM-DD or YYYYMMDD.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        lv_bill_date = CONV d( lv_date_str ).
*
*        " Validate the actual calendar date
*        SELECT SINGLE
*               dats_is_valid( @lv_bill_date )
*          FROM i_deliverydocumentitem
*          WHERE deliverydocument = @lv_del_num_in
*          INTO @DATA(lv_date_valid).
*
*        IF sy-subrc = 0 AND lv_date_valid <> 1.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message =
*            'Billing date is not a valid calendar date.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        ls_response-requested_billing_date =
*          |{ lv_bill_date DATE = ISO }|.
*
*        "------------------------------------------------------------
*        " 5. Read delivery items
*        "------------------------------------------------------------
*        SELECT deliverydocumentitem,
*               actualdeliveryquantity
*          FROM i_deliverydocumentitem
*          WHERE deliverydocument = @lv_del_num_in
*          INTO TABLE @DATA(lt_del_items).
*
*        IF lt_del_items IS INITIAL.
*
*          response->set_status( i_code = 404 ).
*
*          ls_response-success = abap_false.
*          ls_response-message =
*            |Delivery { wa_req-delivery_number } not found or empty.|.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        SORT lt_del_items BY deliverydocumentitem.
*
*        DELETE lt_del_items
*          WHERE actualdeliveryquantity <= 0.
*
*        IF lt_del_items IS INITIAL.
*
*          response->set_status( i_code = 400 ).
*
*          ls_response-success = abap_false.
*          ls_response-message =
*            'Delivery has no items with positive delivery quantity.'.
*
*          response->set_text(
*            xco_cp_json=>data->from_abap(
*              ls_response )->to_string( ) ).
*
*          RETURN.
*
*        ENDIF.
*
*        "------------------------------------------------------------
*        " 6. Calculate passes, preserving fractional quantities
*        "------------------------------------------------------------
*        LOOP AT lt_del_items INTO DATA(ls_item_chk).
*
*          lv_requested_passes = ceil(
*            CONV decfloat34(
*              ls_item_chk-actualdeliveryquantity )
*            / CONV decfloat34( lv_lot_size ) ).
*
*          IF lv_requested_passes > lv_total_invoices.
*            lv_total_invoices = CONV i(
*              lv_requested_passes ).
*          ENDIF.
*
*        ENDLOOP.
*
*        ls_response-expected_creation_passes =
*          lv_total_invoices.
*
*        "------------------------------------------------------------
*        " 7. Create each split in its own transaction
*        "------------------------------------------------------------
*        DO lv_total_invoices TIMES.
*
*          DATA(lv_index) = sy-index.
*
*          CLEAR:
*            lt_action_param,
*            ls_param_line,
*            lt_reference,
*            ls_ref_line,
*            lt_invoice_items,
*            lv_pass_document.
*
*          lv_processed_qty =
*            CONV decfloat34( lv_index - 1 )
*            * CONV decfloat34( lv_lot_size ).
*
*          LOOP AT lt_del_items INTO DATA(ls_item).
*
*            DATA lv_remaining_qty
*              LIKE ls_item-actualdeliveryquantity.
*
*            DATA lv_current_bill_qty
*              LIKE ls_item-actualdeliveryquantity.
*
*            lv_remaining_qty =
*              ls_item-actualdeliveryquantity
*              - lv_processed_qty.
*
*            IF lv_remaining_qty <= 0.
*              CONTINUE.
*            ENDIF.
*
*            IF lv_remaining_qty > lv_lot_size.
*              lv_current_bill_qty = lv_lot_size.
*            ELSE.
*              lv_current_bill_qty = lv_remaining_qty.
*            ENDIF.
*
*            APPEND VALUE #(
*              sddocumentitem  =
*                ls_item-deliverydocumentitem
*              billingquantity =
*                lv_current_bill_qty
*              %control = VALUE #(
*                sddocumentitem =
*                  if_abap_behv=>mk-on
*                billingquantity =
*                  if_abap_behv=>mk-on ) )
*              TO lt_invoice_items.
*
*          ENDLOOP.
*
*          IF lt_invoice_items IS INITIAL.
*            CONTINUE.
*          ENDIF.
*
*          " Reference contains delivery and requested quantities
*          ls_ref_line = VALUE #(
*            sddocument = lv_del_num_in
*            _item      = lt_invoice_items
*            %control   = VALUE #(
*              sddocument = if_abap_behv=>mk-on
*              _item      = if_abap_behv=>mk-on ) ).
*
*          ls_param_line-%cid =
*            |CID_SPLIT_DOC_{ lv_index }|.
*
*          ls_param_line-%param = VALUE #(
*            _reference = VALUE #( ( ls_ref_line ) )
*            %control   = VALUE #(
*              _reference = if_abap_behv=>mk-on ) ).
*
*          " IMPORTANT: billing date override at action control level
*          ls_param_line-%param-_control-defaultbillingdocumentdate =
*            lv_bill_date.
*
*          ls_param_line-%param-_control-%control-defaultbillingdocumentdate =
*            if_abap_behv=>mk-on.
*
*          ls_param_line-%param-%control-_control =
*            if_abap_behv=>mk-on.
*
*          APPEND ls_param_line TO lt_action_param.
*
*          " No post-create UPDATE of the billing date
*          MODIFY ENTITIES OF i_billingdocumenttp
*            ENTITY billingdocument
*              EXECUTE createfromsddocument
*              FROM lt_action_param
*            MAPPED   DATA(ls_mapped)
*            FAILED   DATA(ls_failed)
*            REPORTED DATA(ls_reported).
*
*          LOOP AT ls_reported-billingdocument
*            INTO DATA(ls_action_message).
*
*            IF ls_action_message-%msg IS BOUND.
*
*              lv_info_msg =
*                lv_info_msg
*                && |[Create pass { lv_index }] |
*                && ls_action_message-%msg->if_message~get_text( )
*                && cl_abap_char_utilities=>newline.
*
*            ENDIF.
*
*          ENDLOOP.
*
*          IF ls_failed IS NOT INITIAL.
*
*            lv_error_msg =
*              lv_error_msg
*              && |Creation failed at pass { lv_index }. |
*              && cl_abap_char_utilities=>newline.
*
*            ROLLBACK ENTITIES.
*
*            " Stop: previous passes may already be committed
*            EXIT.
*
*          ENDIF.
*
*          COMMIT ENTITIES
*            RESPONSE OF i_billingdocumenttp
*            FAILED   DATA(ls_cmt_failed)
*            REPORTED DATA(ls_cmt_reported).
*
*          DATA(lv_commit_subrc) = sy-subrc.
*
*          LOOP AT ls_cmt_reported-billingdocument
*            INTO DATA(ls_commit_message).
*
*            IF ls_commit_message-%msg IS BOUND.
*
*              lv_info_msg =
*                lv_info_msg
*                && |[Save pass { lv_index }] |
*                && ls_commit_message-%msg->if_message~get_text( )
*                && cl_abap_char_utilities=>newline.
*
*            ENDIF.
*
*          ENDLOOP.
*
*          IF lv_commit_subrc <> 0
*             OR ls_cmt_failed IS NOT INITIAL.
*
*            lv_error_msg =
*              lv_error_msg
*              && |Save failed at pass { lv_index }. |
*              && cl_abap_char_utilities=>newline.
*
*            ROLLBACK ENTITIES.
*            EXIT.
*
*          ENDIF.
*
*          lv_success_count = lv_success_count + 1.
*
*          " Preserve your existing document-number extraction.
*          " REPORTED is also a message container, so verify that a
*          " document number was actually returned before using it.
*          LOOP AT ls_cmt_reported-billingdocument
*            INTO DATA(ls_bill).
*
*            IF ls_bill-billingdocument IS INITIAL.
*              CONTINUE.
*            ENDIF.
*
*            lv_pass_document = abap_true.
*            CLEAR lv_saved_date.
*
*            SELECT SINGLE billingdocumentdate
*              FROM i_billingdocument
*              WHERE billingdocument =
*                @ls_bill-billingdocument
*              INTO @lv_saved_date.
*
*            DATA(lv_read_subrc) = sy-subrc.
*
*            DATA(lv_document_text) =
*              |{ ls_bill-billingdocument }|.
*
*            IF lv_read_subrc = 0.
*
*              lv_document_text =
*                lv_document_text
*                && | (sent: { lv_bill_date DATE = ISO }, |
*                && |saved: { lv_saved_date DATE = ISO })|.
*
*              IF lv_saved_date <> lv_bill_date.
*
*                lv_dates_match = abap_false.
*
*                lv_error_msg =
*                  lv_error_msg
*                  && |Billing date mismatch for |
*                  && |{ ls_bill-billingdocument }. |
*                  && cl_abap_char_utilities=>newline.
*
*              ENDIF.
*
*            ELSE.
*
*              lv_dates_match = abap_false.
*
*              lv_document_text =
*                lv_document_text
*                && ' (saved date could not be read)'.
*
*              lv_error_msg =
*                lv_error_msg
*                && |Could not verify saved date for |
*                && |{ ls_bill-billingdocument }. |
*                && cl_abap_char_utilities=>newline.
*
*            ENDIF.
*
*            READ TABLE ls_response-billing_documents
*              WITH KEY table_line = lv_document_text
*              TRANSPORTING NO FIELDS.
*
*            IF sy-subrc <> 0.
*
*              APPEND lv_document_text
*                TO ls_response-billing_documents.
*
*            ENDIF.
*
*          ENDLOOP.
*
*          IF lv_pass_document = abap_false.
*
*            lv_dates_match = abap_false.
*
*            lv_info_msg =
*              lv_info_msg
*              && |[Pass { lv_index }] Save succeeded, |
*              && |but no document number was returned in |
*              && |COMMIT REPORTED; saved date was not verified.|
*              && cl_abap_char_utilities=>newline.
*
*          ENDIF.
*
*          " Stop further billing if the requested date was not verified
*          IF lv_dates_match = abap_false.
*            EXIT.
*          ENDIF.
*
*        ENDDO.
*
*        "------------------------------------------------------------
*        " 8. Build final response
*        "------------------------------------------------------------
*        ls_response-successful_passes = lv_success_count.
*
*        IF lv_success_count = lv_total_invoices
*           AND lv_success_count > 0
*           AND lv_dates_match = abap_true.
*
*          ls_response-success = abap_true.
*
*          ls_response-message =
*            |Completed { lv_success_count } creation pass(es). |
*            && |Returned billing dates match |
*            && |{ lv_bill_date DATE = ISO }.|.
*
*          response->set_status( i_code = 201 ).
*
*        ELSEIF lv_success_count > 0.
*
*          ls_response-success = abap_false.
*
*          ls_response-message =
*            |Committed { lv_success_count } of |
*            && |{ lv_total_invoices } planned creation pass(es). |
*            && |Processing stopped or date verification failed. |
*            && |Documents already committed were not rolled back. |
*            && |Check billing documents before retrying.|.
*
*          response->set_status( i_code = 200 ).
*
*        ELSE.
*
*          ls_response-success = abap_false.
*
*          ls_response-message =
*            'No creation pass completed successfully.'.
*
*          response->set_status( i_code = 500 ).
*
*        ENDIF.
*
*        ls_response-details =
*          lv_error_msg && lv_info_msg.
*
*        response->set_text(
*          xco_cp_json=>data->from_abap(
*            ls_response )->to_string( ) ).
*
*      CATCH cx_root INTO DATA(lx_critical).
*
*        ROLLBACK ENTITIES.
*
*        ls_response-success = abap_false.
*
*        ls_response-successful_passes =
*          lv_success_count.
*
*        ls_response-message =
*          |Exception: { lx_critical->get_text( ) }|.
*
*        IF lv_success_count > 0.
*
*          ls_response-message =
*            ls_response-message
*            && | Earlier creation passes were already committed; |
*            && |check existing billing documents before retrying.|.
*
*        ENDIF.
*
*        ls_response-details =
*          lv_error_msg && lv_info_msg.
*
*        response->set_status( i_code = 500 ).
*
*        response->set_text(
*          xco_cp_json=>data->from_abap(
*            ls_response )->to_string( ) ).
*
*    ENDTRY.
*
*  ENDMETHOD.
*
*ENDCLASS.
CLASS zcl_hs_splitbillingdocument DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    TYPES:
      BEGIN OF ty_billing_request,
        delivery_number TYPE string,
        lot_size        TYPE string,
        billing_date    TYPE string,
      END OF ty_billing_request.

    TYPES:
      ty_billing_documents TYPE STANDARD TABLE OF string
                           WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_billing_response,
        success                  TYPE abap_bool,
        message                  TYPE string,
        received_billing_date    TYPE string,
        requested_billing_date   TYPE string,
        expected_creation_passes TYPE i,
        successful_passes        TYPE i,
        billing_documents        TYPE ty_billing_documents,
        details                  TYPE string,
      END OF ty_billing_response.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_HS_SPLITBILLINGDOCUMENT IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA:
      wa_req              TYPE ty_billing_request,
      ls_response         TYPE ty_billing_response,
      lv_del_num_in       TYPE vbeln_vl,
      lv_lot_size         TYPE i,
      lv_bill_date        TYPE d,
      lv_saved_date       TYPE d,
      lv_date_str         TYPE string,
      lv_error_msg        TYPE string,
      lv_info_msg         TYPE string,
      lv_total_invoices   TYPE i,
      lv_success_count    TYPE i,
      lv_dates_match      TYPE abap_bool VALUE abap_true,
      lv_pass_document    TYPE abap_bool,
      lv_requested_passes TYPE decfloat34,
      lv_processed_qty    TYPE decfloat34.

    DATA:
      lt_action_param TYPE TABLE FOR ACTION IMPORT
                        i_billingdocumenttp~createfromsddocument.

    DATA:
      ls_param_line LIKE LINE OF lt_action_param.

    DATA:
      lt_reference LIKE ls_param_line-%param-_reference.

    DATA:
      ls_ref_line LIKE LINE OF lt_reference.

    DATA:
      lt_invoice_items LIKE ls_ref_line-_item.

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Methods'
      i_value = 'POST, OPTIONS' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Headers'
      i_value = 'Content-Type, Authorization, X-CSRF-Token' ).

    response->set_header_field(
      i_name  = 'Content-Type'
      i_value = 'application/json' ).

    IF request->get_method( ) = 'OPTIONS'.
      response->set_status( i_code = 204 ).
      RETURN.
    ENDIF.

    IF request->get_method( ) <> 'POST'.

      response->set_status( i_code = 405 ).

      ls_response-success = abap_false.
      ls_response-message = 'Only POST requests are supported.'.

      response->set_text(
        xco_cp_json=>data->from_abap(
          ls_response )->to_string( ) ).

      RETURN.

    ENDIF.

    TRY.

        DATA(lv_body) = request->get_text( ).

        "------------------------------------------------------------
        " 1. Parse JSON
        "------------------------------------------------------------
        TRY.

            xco_cp_json=>data->from_string(
              lv_body )->write_to( REF #( wa_req ) ).

          CATCH cx_root INTO DATA(lx_parse).

            response->set_status( i_code = 400 ).

            ls_response-success = abap_false.
            ls_response-message =
              |JSON parsing error: { lx_parse->get_text( ) }|.

            response->set_text(
              xco_cp_json=>data->from_abap(
                ls_response )->to_string( ) ).

            RETURN.

        ENDTRY.

        ls_response-received_billing_date =
          wa_req-billing_date.

        "------------------------------------------------------------
        " 2. Validate delivery
        "------------------------------------------------------------
        IF wa_req-delivery_number IS INITIAL.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message = 'Delivery number is required.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        lv_del_num_in =
          |{ wa_req-delivery_number ALPHA = IN }|.

        "------------------------------------------------------------
        " 3. Validate lot size: positive whole number
        "------------------------------------------------------------
        IF wa_req-lot_size IS INITIAL
           OR wa_req-lot_size CN '0123456789'.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Lot size must be a positive whole number.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        TRY.

            lv_lot_size = CONV i( wa_req-lot_size ).

          CATCH cx_root INTO DATA(lx_lot).

            response->set_status( i_code = 400 ).

            ls_response-success = abap_false.
            ls_response-message =
              |Invalid lot size: { lx_lot->get_text( ) }|.

            response->set_text(
              xco_cp_json=>data->from_abap(
                ls_response )->to_string( ) ).

            RETURN.

        ENDTRY.

        IF lv_lot_size <= 0.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Lot size must be greater than zero.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------------
        " 4. Validate and convert billing date
        "------------------------------------------------------------
        IF wa_req-billing_date IS INITIAL.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message = 'Billing date is required.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        lv_date_str = wa_req-billing_date.

        IF strlen( lv_date_str ) = 10.

          IF lv_date_str+4(1) <> '-'
             OR lv_date_str+7(1) <> '-'.

            response->set_status( i_code = 400 ).

            ls_response-success = abap_false.
            ls_response-message =
              'Billing date must be YYYY-MM-DD or YYYYMMDD.'.

            response->set_text(
              xco_cp_json=>data->from_abap(
                ls_response )->to_string( ) ).

            RETURN.

          ENDIF.

          lv_date_str = replace(
            val  = lv_date_str
            sub  = '-'
            with = ''
            occ  = 0 ).

        ENDIF.

        IF strlen( lv_date_str ) <> 8
           OR lv_date_str CN '0123456789'.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Billing date must be YYYY-MM-DD or YYYYMMDD.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        lv_bill_date = CONV d( lv_date_str ).

        SELECT SINGLE
               dats_is_valid( @lv_bill_date )
          FROM i_deliverydocumentitem
          WHERE deliverydocument = @lv_del_num_in
          INTO @DATA(lv_date_valid).

        IF sy-subrc = 0 AND lv_date_valid <> 1.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Billing date is not a valid calendar date.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        ls_response-requested_billing_date =
          |{ lv_bill_date DATE = ISO }|.

        "------------------------------------------------------------
        " 5. Read delivery items
        "------------------------------------------------------------
        SELECT deliverydocumentitem,
               actualdeliveryquantity
          FROM i_deliverydocumentitem
          WHERE deliverydocument = @lv_del_num_in
          INTO TABLE @DATA(lt_del_items).

        IF lt_del_items IS INITIAL.

          response->set_status( i_code = 404 ).

          ls_response-success = abap_false.
          ls_response-message =
            |Delivery { wa_req-delivery_number } not found or empty.|.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        SORT lt_del_items BY deliverydocumentitem.

        DELETE lt_del_items
          WHERE actualdeliveryquantity <= 0.

        IF lt_del_items IS INITIAL.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Delivery has no items with positive delivery quantity.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------------
        " 6. Calculate complete lots only
        "    Quantity 10 / lot size 3 = 3 creation passes
        "    The remainder is not included in billing
        "------------------------------------------------------------
        CLEAR lv_total_invoices.

        LOOP AT lt_del_items INTO DATA(ls_item_chk).

          lv_requested_passes = floor(
            CONV decfloat34(
              ls_item_chk-actualdeliveryquantity )
            / CONV decfloat34( lv_lot_size ) ).

          IF lv_requested_passes > lv_total_invoices.

            lv_total_invoices =
              CONV i( lv_requested_passes ).

          ENDIF.

        ENDLOOP.

        ls_response-expected_creation_passes =
          lv_total_invoices.

        IF lv_total_invoices = 0.

          ls_response-success = abap_false.

          ls_response-message =
            |No complete lot is available for billing. |
            && |Lot size: { lv_lot_size }. |
            && |Delivery quantities remain unchanged.|.

          response->set_status( i_code = 200 ).

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------------
        " 7. Create complete-lot splits
        "------------------------------------------------------------
        DO lv_total_invoices TIMES.

          DATA(lv_index) = sy-index.

          CLEAR:
            lt_action_param,
            ls_param_line,
            lt_reference,
            ls_ref_line,
            lt_invoice_items,
            lv_pass_document.

          lv_processed_qty =
            CONV decfloat34( lv_index - 1 )
            * CONV decfloat34( lv_lot_size ).

          LOOP AT lt_del_items INTO DATA(ls_item).

            DATA lv_remaining_qty
              LIKE ls_item-actualdeliveryquantity.

            DATA lv_current_bill_qty
              LIKE ls_item-actualdeliveryquantity.

            lv_remaining_qty =
              ls_item-actualdeliveryquantity
              - lv_processed_qty.

            " Do not bill a partial lot for this item
            IF lv_remaining_qty < lv_lot_size.
              CONTINUE.
            ENDIF.

            " Always request exactly one complete lot
            lv_current_bill_qty = lv_lot_size.

            APPEND VALUE #(
              sddocumentitem =
                ls_item-deliverydocumentitem
              billingquantity =
                lv_current_bill_qty
              %control = VALUE #(
                sddocumentitem =
                  if_abap_behv=>mk-on
                billingquantity =
                  if_abap_behv=>mk-on ) )
              TO lt_invoice_items.

          ENDLOOP.

          IF lt_invoice_items IS INITIAL.
            CONTINUE.
          ENDIF.

          " Reference contains delivery and complete-lot quantities
          ls_ref_line = VALUE #(
            sddocument = lv_del_num_in
            _item      = lt_invoice_items
            %control   = VALUE #(
              sddocument = if_abap_behv=>mk-on
              _item      = if_abap_behv=>mk-on ) ).

          ls_param_line-%cid =
            |CID_SPLIT_DOC_{ lv_index }|.

          ls_param_line-%param = VALUE #(
            _reference = VALUE #( ( ls_ref_line ) )
            %control   = VALUE #(
              _reference = if_abap_behv=>mk-on ) ).

          " Keep the working billing-date override
          ls_param_line-%param-_control-defaultbillingdocumentdate =
            lv_bill_date.

          ls_param_line-%param-_control-%control-defaultbillingdocumentdate =
            if_abap_behv=>mk-on.

          ls_param_line-%param-%control-_control =
            if_abap_behv=>mk-on.

          APPEND ls_param_line TO lt_action_param.

          MODIFY ENTITIES OF i_billingdocumenttp
            ENTITY billingdocument
              EXECUTE createfromsddocument
              FROM lt_action_param
            MAPPED   DATA(ls_mapped)
            FAILED   DATA(ls_failed)
            REPORTED DATA(ls_reported).

          LOOP AT ls_reported-billingdocument
            INTO DATA(ls_action_message).

            IF ls_action_message-%msg IS BOUND.

              lv_info_msg =
                lv_info_msg
                && |[Create pass { lv_index }] |
                && ls_action_message-%msg->if_message~get_text( )
                && cl_abap_char_utilities=>newline.

            ENDIF.

          ENDLOOP.

          IF ls_failed IS NOT INITIAL.

            lv_error_msg =
              lv_error_msg
              && |Creation failed at pass { lv_index }. |
              && cl_abap_char_utilities=>newline.

            ROLLBACK ENTITIES.

            " Previous successful passes remain committed
            EXIT.

          ENDIF.

          COMMIT ENTITIES
            RESPONSE OF i_billingdocumenttp
            FAILED   DATA(ls_cmt_failed)
            REPORTED DATA(ls_cmt_reported).

          DATA(lv_commit_subrc) = sy-subrc.

          LOOP AT ls_cmt_reported-billingdocument
            INTO DATA(ls_commit_message).

            IF ls_commit_message-%msg IS BOUND.

              lv_info_msg =
                lv_info_msg
                && |[Save pass { lv_index }] |
                && ls_commit_message-%msg->if_message~get_text( )
                && cl_abap_char_utilities=>newline.

            ENDIF.

          ENDLOOP.

          IF lv_commit_subrc <> 0
             OR ls_cmt_failed IS NOT INITIAL.

            lv_error_msg =
              lv_error_msg
              && |Save failed at pass { lv_index }. |
              && cl_abap_char_utilities=>newline.

            ROLLBACK ENTITIES.
            EXIT.

          ENDIF.

          lv_success_count = lv_success_count + 1.

          " Preserve the existing document-number extraction
          LOOP AT ls_cmt_reported-billingdocument
            INTO DATA(ls_bill).

            IF ls_bill-billingdocument IS INITIAL.
              CONTINUE.
            ENDIF.

            lv_pass_document = abap_true.
            CLEAR lv_saved_date.

            SELECT SINGLE billingdocumentdate
              FROM i_billingdocument
              WHERE billingdocument =
                @ls_bill-billingdocument
              INTO @lv_saved_date.

            DATA(lv_read_subrc) = sy-subrc.

            DATA(lv_document_text) =
              |{ ls_bill-billingdocument }|.

            IF lv_read_subrc = 0.

              lv_document_text =
                lv_document_text
                && | (sent: { lv_bill_date DATE = ISO }, |
                && |saved: { lv_saved_date DATE = ISO })|.

              IF lv_saved_date <> lv_bill_date.

                lv_dates_match = abap_false.

                lv_error_msg =
                  lv_error_msg
                  && |Billing date mismatch for |
                  && |{ ls_bill-billingdocument }. |
                  && cl_abap_char_utilities=>newline.

              ENDIF.

            ELSE.

              lv_dates_match = abap_false.

              lv_document_text =
                lv_document_text
                && ' (saved date could not be read)'.

              lv_error_msg =
                lv_error_msg
                && |Could not verify saved date for |
                && |{ ls_bill-billingdocument }. |
                && cl_abap_char_utilities=>newline.

            ENDIF.

            READ TABLE ls_response-billing_documents
              WITH KEY table_line = lv_document_text
              TRANSPORTING NO FIELDS.

            IF sy-subrc <> 0.

              APPEND lv_document_text
                TO ls_response-billing_documents.

            ENDIF.

          ENDLOOP.

          IF lv_pass_document = abap_false.

            lv_dates_match = abap_false.

            lv_info_msg =
              lv_info_msg
              && |[Pass { lv_index }] Save succeeded, |
              && |but no document number was returned in |
              && |COMMIT REPORTED; saved date was not verified.|
              && cl_abap_char_utilities=>newline.

          ENDIF.

          IF lv_dates_match = abap_false.
            EXIT.
          ENDIF.

        ENDDO.

        "------------------------------------------------------------
        " 8. Build final response
        "------------------------------------------------------------
        ls_response-successful_passes =
          lv_success_count.

        IF lv_success_count = lv_total_invoices
           AND lv_success_count > 0
           AND lv_dates_match = abap_true.

          ls_response-success = abap_true.

          ls_response-message =
            |Completed { lv_success_count } full-lot |
            && |creation pass(es). |
            && |Partial-lot quantities were not included |
            && |in the billing requests. |
            && |Returned billing dates match |
            && |{ lv_bill_date DATE = ISO }.|.

          response->set_status( i_code = 201 ).

        ELSEIF lv_success_count > 0.

          ls_response-success = abap_false.

          ls_response-message =
            |Committed { lv_success_count } of |
            && |{ lv_total_invoices } planned creation pass(es). |
            && |Processing stopped or date verification failed. |
            && |Documents already committed were not rolled back. |
            && |Check billing documents before retrying.|.

          response->set_status( i_code = 200 ).

        ELSE.

          ls_response-success = abap_false.

          ls_response-message =
            'No creation pass completed successfully.'.

          response->set_status( i_code = 500 ).

        ENDIF.

        ls_response-details =
          lv_error_msg && lv_info_msg.

        response->set_text(
          xco_cp_json=>data->from_abap(
            ls_response )->to_string( ) ).

      CATCH cx_root INTO DATA(lx_critical).

        ROLLBACK ENTITIES.

        ls_response-success = abap_false.

        ls_response-successful_passes =
          lv_success_count.

        ls_response-message =
          |Exception: { lx_critical->get_text( ) }|.

        IF lv_success_count > 0.

          ls_response-message =
            ls_response-message
            && | Earlier creation passes were already committed; |
            && |check existing billing documents before retrying.|.

        ENDIF.

        ls_response-details =
          lv_error_msg && lv_info_msg.

        response->set_status( i_code = 500 ).

        response->set_text(
          xco_cp_json=>data->from_abap(
            ls_response )->to_string( ) ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
