CLASS zcl_hs_linerej DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_linerej_request,
             manufacturingorder TYPE string,
             operationorphase   TYPE string,
             confirmationgroup  TYPE string,
             orderconfirmation  TYPE string,
             totalweight        TYPE string,
             materialdocument   TYPE string,
           END OF ty_linerej_request.

    CLASS-METHODS save_linerej
      IMPORTING
        is_request        TYPE ty_linerej_request
      EXPORTING
        ev_success        TYPE abap_bool
      RETURNING
        VALUE(rv_message) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_LINEREJ IMPLEMENTATION.


  METHOD save_linerej.

    DATA: lt_linerej   TYPE TABLE OF zdt_linerej,
          ls_linerej   TYPE zdt_linerej,
          lv_timestamp TYPE timestampl.

    ev_success = abap_false.

    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).
    GET TIME STAMP FIELD lv_timestamp.

    IF is_request-manufacturingorder IS INITIAL.
      rv_message = 'Manufacturing Order is required'.
      RETURN.
    ENDIF.

    IF is_request-materialdocument IS INITIAL.
      rv_message = 'Material Document is required'.
      RETURN.
    ENDIF.

    IF is_request-orderconfirmation IS INITIAL.
      rv_message = 'Order Confirmation is required'.
      RETURN.
    ENDIF.

    APPEND VALUE #(
      manufacturingorder = is_request-manufacturingorder
      operationorphase    = is_request-operationorphase
      confirmationgroup   = is_request-confirmationgroup
      orderconfirmation   = is_request-orderconfirmation
      totalweight         = CONV #( is_request-totalweight )
      materialdocument    = is_request-materialdocument
      createdat           = lv_timestamp
      createdby           = lv_user
      lastchangedby       = lv_user
      lastchangedat       = lv_timestamp
    ) TO lt_linerej.

    READ TABLE lt_linerej INDEX 1 INTO ls_linerej.

    INSERT zdt_linerej FROM @ls_linerej.

    IF sy-subrc <> 0.
      rv_message = 'Line Rejection entry could not be saved'.
      RETURN.
    ENDIF.

    COMMIT WORK AND WAIT.

    ev_success = abap_true.
    rv_message = |Success - Material Document: { is_request-materialdocument }|.

  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: wa_req     TYPE ty_linerej_request,
          lv_success TYPE abap_bool.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(body) = request->get_text( ).
    xco_cp_json=>data->from_string( body )->write_to( REF #( wa_req ) ).

    DATA(lv_result_msg) = save_linerej(
      EXPORTING is_request = wa_req
      IMPORTING ev_success = lv_success ).

    IF lv_success = abap_true.
      response->set_status( i_code = 201 ).
    ELSE.
      response->set_status( i_code = 400 ).
    ENDIF.
    response->set_text( lv_result_msg ).

  ENDMETHOD.
ENDCLASS.
