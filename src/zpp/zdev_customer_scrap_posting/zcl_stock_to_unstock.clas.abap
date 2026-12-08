CLASS zcl_stock_to_unstock DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    TYPES: BEGIN OF ty_cbo_request,
             inspectionlot      TYPE string,
             materialdocument   TYPE string,
             scrapquantity      TYPE string,
             machiningrejection TYPE string,
             castingrejection   TYPE string,
             foundryrejection   TYPE string,
             corerejection      TYPE string,
           END OF ty_cbo_request.

    CLASS-METHODS save_stock_to_unstock
      IMPORTING
        is_request        TYPE ty_cbo_request
      EXPORTING
        ev_success        TYPE abap_bool
      RETURNING
        VALUE(rv_message) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_STOCK_TO_UNSTOCK IMPLEMENTATION.


  METHOD save_stock_to_unstock.

    DATA: lt_scraptounstok TYPE TABLE OF zdt_scrptounstok,
          ls_scrap         TYPE zdt_scrptounstok,
          lv_timestamp     TYPE timestampl.

    ev_success = abap_false.

    TRY.

        DATA(lv_uiid) =
          cl_system_uuid=>create_uuid_x16_static( ).

      CATCH cx_uuid_error INTO DATA(lx_uuid).

        rv_message =
          |Unable to generate UUID: { lx_uuid->get_text( ) }|.

        RETURN.

    ENDTRY.

    DATA(lv_user) =
      cl_abap_context_info=>get_user_technical_name( ).

    GET TIME STAMP FIELD lv_timestamp.

    IF is_request-inspectionlot IS INITIAL.
      rv_message = 'Inspection Lot is required'.
      RETURN.
    ENDIF.

    IF is_request-materialdocument IS INITIAL.
      rv_message = 'Material Document is required'.
      RETURN.
    ENDIF.

    APPEND VALUE #(
      uiid                  = lv_uiid
      inspectionlot         = is_request-inspectionlot
      materialdocument      = is_request-materialdocument
      materialdocumentcheck = abap_true
      scrapquantity         = is_request-scrapquantity
      machiningrejection    = is_request-machiningrejection
      castingrejection      = is_request-castingrejection
      foundryrejection      = is_request-foundryrejection
      corerejection         = is_request-corerejection
      createdat             = lv_timestamp
      createdby             = lv_user
      lastchangedby         = lv_user
      lastchangedat         = lv_timestamp
    ) TO lt_scraptounstok.

    READ TABLE lt_scraptounstok
      INDEX 1
      INTO ls_scrap.

    IF sy-subrc <> 0.
      rv_message = 'CBO data could not be prepared'.
      RETURN.
    ENDIF.

    INSERT zdt_scrptounstok
      FROM @ls_scrap.

    IF sy-subrc <> 0.
      rv_message = 'CBO entry could not be saved'.
      RETURN.
    ENDIF.

    ev_success = abap_true.

    rv_message =
      |Success - Material Document: { is_request-materialdocument }|.

  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: wa_req     TYPE ty_cbo_request,
          lv_success TYPE abap_bool.

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    DATA(body) = request->get_text( ).

    xco_cp_json=>data->from_string( body )->write_to(
      REF #( wa_req ) ).

    DATA(lv_result_msg) = save_stock_to_unstock(
      EXPORTING
        is_request = wa_req
      IMPORTING
        ev_success = lv_success ).

    IF lv_success = abap_true.

      response->set_status(
        i_code = 201 ).

    ELSE.

      response->set_status(
        i_code = 400 ).

    ENDIF.

    response->set_text( lv_result_msg ).

  ENDMETHOD.
ENDCLASS.
