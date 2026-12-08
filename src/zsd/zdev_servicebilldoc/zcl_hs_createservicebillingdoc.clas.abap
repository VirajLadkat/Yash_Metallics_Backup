CLASS zcl_hs_createservicebillingdoc DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

    TYPES:
      BEGIN OF ty_billing_request,
        sales_order      TYPE string,
        sales_order_item TYPE string,
        quantity         TYPE string,
        billing_date     TYPE string,
      END OF ty_billing_request.

    TYPES:
      ty_billing_documents TYPE STANDARD TABLE OF string
                           WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_billing_response,
        success                TYPE abap_bool,
        message                TYPE string,
        received_billing_date  TYPE string,
        requested_billing_date TYPE string,
        billing_documents      TYPE ty_billing_documents,
        details                TYPE string,
      END OF ty_billing_response.

  PROTECTED SECTION.

  PRIVATE SECTION.

ENDCLASS.


CLASS zcl_hs_createservicebillingdoc IMPLEMENTATION.

  METHOD if_http_service_extension~handle_request.

    DATA:
      wa_req           TYPE ty_billing_request,
      ls_response      TYPE ty_billing_response,
      lv_so            TYPE c LENGTH 10,
      lv_so_item       TYPE c LENGTH 6,
      lv_qty           TYPE p LENGTH 8 DECIMALS 3,
      lv_bill_date     TYPE d,
      lv_saved_date    TYPE d,
      lv_date_str      TYPE string,
      lv_error_msg     TYPE string,
      lv_info_msg      TYPE string,
      lv_dates_match   TYPE abap_bool VALUE abap_true,
      lv_pass_document TYPE abap_bool.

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

    "---------------------------------------------------------
    " 1. HTTP headers / method handling
    "---------------------------------------------------------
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

        "------------------------------------------------------
        " 2. Parse JSON
        "------------------------------------------------------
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

        ls_response-received_billing_date = wa_req-billing_date.

        "------------------------------------------------------
        " 3. Validate mandatory fields
        "------------------------------------------------------
        IF wa_req-sales_order IS INITIAL
           OR wa_req-sales_order_item IS INITIAL
           OR wa_req-quantity IS INITIAL.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Sales order, sales order item and quantity are required.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------
        " 4. Convert sales order and item to internal format
        "------------------------------------------------------
        lv_so      = |{ wa_req-sales_order ALPHA = IN }|.
        lv_so_item = |{ wa_req-sales_order_item ALPHA = IN }|.

        "------------------------------------------------------
        " 5. Validate quantity
        "------------------------------------------------------
        TRY.

            lv_qty = CONV #( wa_req-quantity ).

          CATCH cx_root.

            response->set_status( i_code = 400 ).

            ls_response-success = abap_false.
            ls_response-message = 'Please enter a valid quantity.'.

            response->set_text(
              xco_cp_json=>data->from_abap(
                ls_response )->to_string( ) ).

            RETURN.

        ENDTRY.

        IF lv_qty <= 0.

          response->set_status( i_code = 400 ).

          ls_response-success = abap_false.
          ls_response-message = 'Quantity must be greater than zero.'.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------
        " 6. Validate and convert billing date (optional)
        "    Accepts YYYY-MM-DD or YYYYMMDD
        "------------------------------------------------------
        IF wa_req-billing_date IS NOT INITIAL.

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
            FROM i_salesdocumentitem
            WHERE salesdocument = @lv_so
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

        ENDIF.

        "------------------------------------------------------
        " 7. Validate sales order and item
        "------------------------------------------------------
        SELECT SINGLE
               salesdocument,
               salesdocumentitem
          FROM i_salesdocumentitem
          WHERE salesdocument     = @lv_so
            AND salesdocumentitem = @lv_so_item
          INTO @DATA(ls_sales_item).

        IF sy-subrc <> 0.

          response->set_status( i_code = 404 ).

          ls_response-success = abap_false.
          ls_response-message =
            |Sales order { wa_req-sales_order } item { wa_req-sales_order_item } not found.|.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------
        " 8. Prepare billing document creation action
        "------------------------------------------------------
        APPEND VALUE #(
          sddocumentitem  = ls_sales_item-salesdocumentitem
          billingquantity = lv_qty
          %control = VALUE #(
            sddocumentitem  = if_abap_behv=>mk-on
            billingquantity = if_abap_behv=>mk-on ) )
          TO lt_invoice_items.

        "C = Sales Order reference
        ls_ref_line = VALUE #(
          sddocument         = lv_so
          sddocumentcategory = 'C'
          _item              = lt_invoice_items
          %control           = VALUE #(
            sddocument         = if_abap_behv=>mk-on
            sddocumentcategory = if_abap_behv=>mk-on
            _item              = if_abap_behv=>mk-on ) ).

        ls_param_line-%cid = 'CID_SERVICE_BILL_1'.

        ls_param_line-%param = VALUE #(
          _reference = VALUE #( ( ls_ref_line ) )
          %control   = VALUE #(
            _reference = if_abap_behv=>mk-on ) ).

        "Billing date override (same mechanism as the split class)
        IF lv_bill_date IS NOT INITIAL.

          ls_param_line-%param-_control-defaultbillingdocumentdate =
            lv_bill_date.

          ls_param_line-%param-_control-%control-defaultbillingdocumentdate =
            if_abap_behv=>mk-on.

          ls_param_line-%param-%control-_control =
            if_abap_behv=>mk-on.

        ENDIF.

        APPEND ls_param_line TO lt_action_param.

        "------------------------------------------------------
        " 9. Execute billing document creation action
        "------------------------------------------------------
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
              && |[Create] |
              && ls_action_message-%msg->if_message~get_text( )
              && cl_abap_char_utilities=>newline.

          ENDIF.

        ENDLOOP.

        IF ls_failed IS NOT INITIAL.

          ROLLBACK ENTITIES.

          response->set_status( i_code = 500 ).

          ls_response-success = abap_false.
          ls_response-message =
            |Billing document creation failed for sales order { wa_req-sales_order } item { wa_req-sales_order_item }.|.
          ls_response-details = lv_info_msg.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------
        " 10. Commit billing document
        "------------------------------------------------------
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
              && |[Save] |
              && ls_commit_message-%msg->if_message~get_text( )
              && cl_abap_char_utilities=>newline.

          ENDIF.

        ENDLOOP.

        IF lv_commit_subrc <> 0
           OR ls_cmt_failed IS NOT INITIAL.

          ROLLBACK ENTITIES.

          response->set_status( i_code = 500 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Save failed while creating the billing document.'.
          ls_response-details = lv_info_msg.

          response->set_text(
            xco_cp_json=>data->from_abap(
              ls_response )->to_string( ) ).

          RETURN.

        ENDIF.

        "------------------------------------------------------
        " 11. Read created billing document and verify date
        "------------------------------------------------------
        LOOP AT ls_cmt_reported-billingdocument
          INTO DATA(ls_bill).

          IF ls_bill-billingdocument IS INITIAL.
            CONTINUE.
          ENDIF.

          lv_pass_document = abap_true.
          CLEAR lv_saved_date.

          SELECT SINGLE billingdocumentdate
            FROM i_billingdocument
            WHERE billingdocument = @ls_bill-billingdocument
            INTO @lv_saved_date.

          DATA(lv_read_subrc) = sy-subrc.

          DATA(lv_document_text) = |{ ls_bill-billingdocument }|.

          IF lv_read_subrc = 0.

            lv_document_text =
              lv_document_text
              && | (saved: { lv_saved_date DATE = ISO })|.

            IF lv_bill_date IS NOT INITIAL
               AND lv_saved_date <> lv_bill_date.

              lv_dates_match = abap_false.

              lv_error_msg =
                lv_error_msg
                && |Billing date mismatch for |
                && |{ ls_bill-billingdocument }: requested |
                && |{ lv_bill_date DATE = ISO }, saved |
                && |{ lv_saved_date DATE = ISO }. |
                && cl_abap_char_utilities=>newline.

            ENDIF.

          ELSE.

            IF lv_bill_date IS NOT INITIAL.
              lv_dates_match = abap_false.
            ENDIF.

            lv_document_text =
              lv_document_text
              && ' (saved date could not be read)'.

          ENDIF.

          APPEND lv_document_text TO ls_response-billing_documents.

        ENDLOOP.

        "------------------------------------------------------
        " 12. Build final response
        "------------------------------------------------------
        IF lv_pass_document = abap_false.

          response->set_status( i_code = 500 ).

          ls_response-success = abap_false.
          ls_response-message =
            'Billing action committed, but the billing document number was not returned. Check the billing document before retrying.'.

        ELSE.

          "Document is already committed, so a date mismatch is
          "reported as a warning, not as a failure (avoids retries
          "that would create duplicate billing documents).
          response->set_status( i_code = 201 ).

          ls_response-success = abap_true.

          IF lv_bill_date IS INITIAL.

            ls_response-message =
              |Billing document created successfully for sales order { wa_req-sales_order } item { wa_req-sales_order_item }.|.

          ELSEIF lv_dates_match = abap_true.

            ls_response-message =
              |Billing document created successfully for sales order { wa_req-sales_order } item { wa_req-sales_order_item }. Billing date { lv_bill_date DATE = ISO } confirmed.|.

          ELSE.

            ls_response-message =
              |Billing document created for sales order { wa_req-sales_order } item { wa_req-sales_order_item }, but the saved billing date differs from the requested { lv_bill_date DATE = ISO }.|.

          ENDIF.

        ENDIF.

        ls_response-details = lv_error_msg && lv_info_msg.

        response->set_text(
          xco_cp_json=>data->from_abap(
            ls_response )->to_string( ) ).

      CATCH cx_root INTO DATA(lx_critical).

        ROLLBACK ENTITIES.

        response->set_status( i_code = 500 ).

        ls_response-success = abap_false.
        ls_response-message =
          |Exception: { lx_critical->get_text( ) }|.
        ls_response-details = lv_error_msg && lv_info_msg.

        response->set_text(
          xco_cp_json=>data->from_abap(
            ls_response )->to_string( ) ).

    ENDTRY.

  ENDMETHOD.

ENDCLASS.
