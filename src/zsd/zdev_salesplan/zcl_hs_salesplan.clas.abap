CLASS zcl_hs_salesplan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    TYPES: BEGIN OF ty_salesplan_item,
             srno         TYPE string,
             material     TYPE string,
             materialname TYPE string,
             scheduleqty  TYPE string,
             planqty      TYPE string,
           END OF ty_salesplan_item.

    TYPES tt_salesplan_item TYPE STANDARD TABLE OF ty_salesplan_item
      WITH NON-UNIQUE KEY srno material.

    TYPES: BEGIN OF ty_salesplan_request,
             scheduleno       TYPE string,
             creationdate     TYPE string,
             customer         TYPE string,
             customername     TYPE string,
             referenceno      TYPE string,
             referencedate    TYPE string,
             salestype        TYPE string,
             schedulemonth    TYPE string,
             salesplanmonth   TYPE string,
             totalscheduleqty TYPE string,
             totalplannedqty  TYPE string,
             remarks          TYPE string,
             to_item          TYPE tt_salesplan_item,
           END OF ty_salesplan_request.

    TYPES: BEGIN OF ty_response,
             scheduleno TYPE string,
             message    TYPE string,
           END OF ty_response.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_HS_SALESPLAN IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg     TYPE string,
          lv_msg_text      TYPE string,
          lv_formatted_msg TYPE string,
          ls_header        TYPE zdt_salesplanh,
          lt_items         TYPE TABLE OF zdt_salesplani,
          ls_item          TYPE zdt_salesplani,
          lv_timestamp     TYPE timestampl,
          lv_header_uuid   TYPE sysuuid_x16,
          lv_child_uuid    TYPE sysuuid_x16,
          lv_is_update     TYPE abap_bool VALUE abap_false.

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    DATA(body) = request->get_text( ).

    DATA: wa_req TYPE ty_salesplan_request.

    xco_cp_json=>data->from_string( body )->write_to(
      REF #( wa_req ) ).

    IF wa_req-customer IS INITIAL.

      lv_msg_text = 'Customer is required'.

      response->set_status( i_code = 400 ).
      response->set_text( lv_msg_text ).

      RETURN.

    ENDIF.

    IF wa_req-schedulemonth IS INITIAL.

      lv_msg_text = 'Schedule Month is required'.

      response->set_status( i_code = 400 ).
      response->set_text( lv_msg_text ).

      RETURN.

    ENDIF.

    IF wa_req-to_item IS INITIAL.

      lv_msg_text = 'At least one item line is required'.

      response->set_status( i_code = 400 ).
      response->set_text( lv_msg_text ).

      RETURN.

    ENDIF.

    IF wa_req-scheduleno IS NOT INITIAL.

      SELECT SINGLE uuid
        FROM zdt_salesplanh
        WHERE scheduleno    = @wa_req-scheduleno
          AND customer      = @wa_req-customer
          AND schedulemonth = @wa_req-schedulemonth
        INTO @lv_header_uuid.

      IF sy-subrc = 0.
        lv_is_update = abap_true.
      ENDIF.

    ENDIF.

    IF lv_is_update = abap_false.

      DATA: lv_existing_scheduleno TYPE zdt_salesplanh-scheduleno.

      SELECT SINGLE scheduleno
        FROM zdt_salesplanh
        WHERE customer      = @wa_req-customer
          AND schedulemonth = @wa_req-schedulemonth
        INTO @lv_existing_scheduleno.

      IF sy-subrc = 0.

        lv_msg_text =
          |A Sales Plan already exists for Customer { wa_req-customer } | &&
          |({ wa_req-customername }) for Schedule Month { wa_req-schedulemonth }. | &&
          |Existing Schedule No: { lv_existing_scheduleno }|.

        response->set_status( i_code = 400 ).
        response->set_text( lv_msg_text ).

        RETURN.

      ENDIF.

      TRY.

          lv_header_uuid =
            cl_system_uuid=>create_uuid_x16_static( ).

        CATCH cx_uuid_error INTO DATA(lx_header_uuid).

          lv_msg_text =
            |Unable to generate Header UUID: { lx_header_uuid->get_text( ) }|.

          response->set_status( i_code = 400 ).
          response->set_text( lv_msg_text ).

          RETURN.

      ENDTRY.

    ENDIF.

    IF lv_is_update = abap_true.

      DATA: lv_data_matches       TYPE abap_bool VALUE abap_true,
            ls_existing_header    TYPE zdt_salesplanh,
            lt_existing_items     TYPE TABLE OF zdt_salesplani,
            lt_payload_items_cmp  TYPE tt_salesplan_item,
            lt_existing_items_cmp TYPE tt_salesplan_item.

      SELECT SINGLE *
        FROM zdt_salesplanh
        WHERE uuid = @lv_header_uuid
        INTO @ls_existing_header.

      IF ls_existing_header-creationdate     = wa_req-creationdate     AND
         ls_existing_header-customername     = wa_req-customername     AND
         ls_existing_header-referenceno      = wa_req-referenceno      AND
         ls_existing_header-referencedate    = wa_req-referencedate    AND
         ls_existing_header-salestype        = wa_req-salestype        AND
         ls_existing_header-totalscheduleqty = wa_req-totalscheduleqty AND
         ls_existing_header-totalplannedqty  = wa_req-totalplannedqty  AND
         ls_existing_header-remarks          = wa_req-remarks.

        SELECT *
          FROM zdt_salesplani
          WHERE uuid = @lv_header_uuid
          INTO TABLE @lt_existing_items.

        IF lines( lt_existing_items ) = lines( wa_req-to_item ).

          lt_payload_items_cmp = VALUE #(
            FOR ls_pi IN wa_req-to_item (
              srno         = ls_pi-srno
              material     = |{ ls_pi-material ALPHA = IN }|
              materialname = ls_pi-materialname
              scheduleqty  = ls_pi-scheduleqty
              planqty      = ls_pi-planqty
            )
          ).

          lt_existing_items_cmp = VALUE #(
            FOR ls_ei IN lt_existing_items (
              srno         = ls_ei-srno
              material     = ls_ei-material
              materialname = ls_ei-materialname
              scheduleqty  = ls_ei-scheduleqty
              planqty      = ls_ei-planqty
            )
          ).

          SORT lt_payload_items_cmp BY srno material.
          SORT lt_existing_items_cmp BY srno material.

          IF lt_payload_items_cmp <> lt_existing_items_cmp.
            lv_data_matches = abap_true.
          ENDIF.

        ELSE.

          lv_data_matches = abap_false.

        ENDIF.

      ELSE.

        lv_data_matches = abap_false.

      ENDIF.

      IF lv_data_matches = abap_true.

        lv_msg_text =
          |Sales Plan for Schedule No: { wa_req-scheduleno } is already updated with this data|.

        DATA(ls_response_nochange) = VALUE ty_response(
          scheduleno = wa_req-scheduleno
          message    = lv_msg_text
        ).

        DATA(lv_json_nochange) =
          xco_cp_json=>data->from_abap(
            ls_response_nochange
          )->to_string( ).

        response->set_status( i_code = 400 ).

        response->set_header_field(
          i_name  = 'Content-Type'
          i_value = 'application/json' ).

        response->set_text( lv_json_nochange ).

        RETURN.

      ENDIF.

    ENDIF.

    DATA(lv_user) =
      cl_abap_context_info=>get_user_technical_name( ).

    GET TIME STAMP FIELD lv_timestamp.

    ls_header = VALUE #(
      uuid             = lv_header_uuid
      scheduleno       = wa_req-scheduleno
      creationdate     = wa_req-creationdate
      customer         = wa_req-customer
      customername     = wa_req-customername
      referenceno      = wa_req-referenceno
      referencedate    = wa_req-referencedate
      salestype        = wa_req-salestype
      schedulemonth    = wa_req-schedulemonth
      salesplanmonth   = wa_req-salesplanmonth
      totalscheduleqty = wa_req-totalscheduleqty
      totalplannedqty  = wa_req-totalplannedqty
      remarks          = wa_req-remarks
      lastchangedby    = lv_user
      lastchangedat    = lv_timestamp
    ).

    IF lv_is_update = abap_false.

      ls_header-createdby = lv_user.
      ls_header-createdat = lv_timestamp.

    ENDIF.

    TRY.

        IF lv_is_update = abap_true.

          MODIFY zdt_salesplanh FROM @ls_header.

        ELSE.

          INSERT zdt_salesplanh FROM @ls_header.

        ENDIF.

        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE cx_sy_open_sql_db.
        ENDIF.

      CATCH cx_root INTO DATA(lx_header_error).

        TRY.

            lv_msg_text = lx_header_error->get_text( ).

          CATCH cx_root.

            lv_msg_text = 'Error occurred'.

        ENDTRY.

        lv_formatted_msg = lv_msg_text.

        lv_error_msg =
          |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.

    ENDTRY.

    IF lv_error_msg IS NOT INITIAL.

      response->set_status( i_code = 400 ).
      response->set_text( lv_error_msg ).

      RETURN.

    ENDIF.

    IF lv_is_update = abap_true.

      TRY.

          DELETE FROM zdt_salesplani
            WHERE uuid = @lv_header_uuid.

        CATCH cx_root INTO DATA(lx_delete_error).

          TRY.

              lv_msg_text = lx_delete_error->get_text( ).

            CATCH cx_root.

              lv_msg_text =
                'Error occurred while deleting old items'.

          ENDTRY.

          lv_formatted_msg = lv_msg_text.

          lv_error_msg =
            |{ lv_error_msg }Item Delete Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.

      ENDTRY.

      IF lv_error_msg IS NOT INITIAL.

        response->set_status( i_code = 400 ).
        response->set_text( lv_error_msg ).

        RETURN.

      ENDIF.

    ENDIF.

    LOOP AT wa_req-to_item INTO DATA(ls_req_item).

      CLEAR:
        ls_item,
        lv_child_uuid.

      TRY.

          lv_child_uuid =
            cl_system_uuid=>create_uuid_x16_static( ).

        CATCH cx_uuid_error INTO DATA(lx_uuid).

          lv_msg_text =
            |Unable to generate Item UUID: { lx_uuid->get_text( ) }|.

          response->set_status( i_code = 400 ).
          response->set_text( lv_msg_text ).

          RETURN.

      ENDTRY.

      ls_item = VALUE #(
        uuid          = lv_header_uuid
        uuid_child    = lv_child_uuid
        srno          = ls_req_item-srno
        material      = |{ ls_req_item-material ALPHA = IN }|
        materialname  = ls_req_item-materialname
        scheduleqty   = ls_req_item-scheduleqty
        planqty       = ls_req_item-planqty
        createdat     = lv_timestamp
        createdby     = lv_user
        lastchangedby = lv_user
        lastchangedat = lv_timestamp
      ).

      APPEND ls_item TO lt_items.

    ENDLOOP.

    TRY.

        INSERT zdt_salesplani FROM TABLE @lt_items.

        IF sy-subrc <> 0.
          RAISE EXCEPTION TYPE cx_sy_open_sql_db.
        ENDIF.

      CATCH cx_root INTO DATA(lx_item_error).

        IF lv_is_update = abap_false.

          DELETE FROM zdt_salesplanh
            WHERE uuid = @lv_header_uuid.

        ENDIF.

        TRY.

            lv_msg_text = lx_item_error->get_text( ).

          CATCH cx_root.

            lv_msg_text = 'Error occurred'.

        ENDTRY.

        lv_formatted_msg = lv_msg_text.

        lv_error_msg =
          |{ lv_error_msg }Item Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.

    ENDTRY.

    IF lv_error_msg IS NOT INITIAL.

      response->set_status( i_code = 400 ).
      response->set_text( lv_error_msg ).

      RETURN.

    ENDIF.

    COMMIT WORK AND WAIT.

    IF lv_is_update = abap_true.

      lv_msg_text =
        |Sales Plan Updated Successfully for Schedule No: { wa_req-scheduleno }|.

    ELSE.

      lv_msg_text =
        |Sales Plan Saved Successfully for Schedule No: { wa_req-scheduleno }|.

    ENDIF.

    DATA(ls_response) = VALUE ty_response(
      scheduleno = wa_req-scheduleno
      message    = lv_msg_text
    ).

    DATA(lv_json) =
      xco_cp_json=>data->from_abap(
        ls_response
      )->to_string( ).

    response->set_status(
      i_code = COND #(
        WHEN lv_is_update = abap_true
        THEN 200
        ELSE 201
      )
    ).

    response->set_header_field(
      i_name  = 'Content-Type'
      i_value = 'application/json' ).

    response->set_text( lv_json ).

  ENDMETHOD.
ENDCLASS.
