CLASS zcl_hs_customerreturn DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_custreturn_request,
             salesdocument     TYPE string,
             salesdocumentitem TYPE string,
             inspectionlot     TYPE string,
             customer          TYPE string,
             customername      TYPE string,
             plant             TYPE string,
             product           TYPE string,
             productdes        TYPE string,
             orderquantity     TYPE string,
             date1             TYPE string,
             storagelocation   TYPE string,
             description       TYPE string,
             materialdocument  TYPE string,
           END OF ty_custreturn_request.

    "New reusable method
    CLASS-METHODS save_customer_return
      IMPORTING
        is_request        TYPE ty_custreturn_request
      EXPORTING
        ev_success        TYPE abap_bool
      RETURNING
        VALUE(rv_message) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_CUSTOMERRETURN IMPLEMENTATION.


METHOD save_customer_return.

  DATA: lt_custreturn TYPE TABLE OF zdt_custreturn,
        ls_custreturn TYPE zdt_custreturn,
        lv_timestamp  TYPE timestampl.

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

  IF is_request-salesdocument IS INITIAL.

    rv_message = 'Sales Document is required'.

    RETURN.

  ENDIF.

  IF is_request-salesdocumentitem IS INITIAL.

    rv_message = 'Sales Document Item is required'.

    RETURN.

  ENDIF.

  IF is_request-inspectionlot IS INITIAL.

    rv_message = 'Inspection Lot is required'.

    RETURN.

  ENDIF.

  IF is_request-materialdocument IS INITIAL.

    rv_message = 'Material Document is required'.

    RETURN.

  ENDIF.

  APPEND VALUE #(

    uiid =
      lv_uiid

    salesdocument =
      is_request-salesdocument

    salesdocumentitem =
      is_request-salesdocumentitem

    inspectionlot =
      is_request-inspectionlot

    customer =
      is_request-customer

    customername =
      is_request-customername

    plant =
      is_request-plant

    product =
      is_request-product

    productdes =
      is_request-productdes

    orderquantity =
      is_request-orderquantity

    date1 =
      is_request-date1

    storagelocation =
      is_request-storagelocation

    description =
      is_request-description

    materialdocument =
      is_request-materialdocument

    createdat =
      lv_timestamp

    createdby =
      lv_user

    lastchangedby =
      lv_user

    lastchangedat =
      lv_timestamp

  ) TO lt_custreturn.

  READ TABLE lt_custreturn
    INDEX 1
    INTO ls_custreturn.

  INSERT zdt_custreturn
    FROM TABLE @lt_custreturn.

  IF sy-subrc <> 0.

    rv_message =
      'Customer Return entry could not be saved'.

    RETURN.

  ENDIF.

  ev_success = abap_true.

  rv_message =
    |Success - Material Document: { is_request-materialdocument }|.

ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: wa_req     TYPE ty_custreturn_request,
          lv_success TYPE abap_bool.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(body) = request->get_text( ).
    xco_cp_json=>data->from_string( body )->write_to( REF #( wa_req ) ).

    DATA(lv_result_msg) = save_customer_return(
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
