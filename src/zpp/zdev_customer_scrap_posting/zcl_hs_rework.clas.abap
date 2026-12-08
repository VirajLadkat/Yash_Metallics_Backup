CLASS zcl_hs_rework DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    TYPES: BEGIN OF ty_reworkprod_request,
             plant            TYPE string,
             productionorder  TYPE string,
             inspectionlot    TYPE string,
             product          TYPE string,
             productdesc      TYPE string,
             reworkqty        TYPE string,
             uom              TYPE string,
             storageloc       TYPE string,
             reworkdate       TYPE string,
             materialdocument TYPE string,
           END OF ty_reworkprod_request.

    CLASS-METHODS save_rework
      IMPORTING
        is_request        TYPE ty_reworkprod_request
      EXPORTING
        ev_success        TYPE abap_bool
      RETURNING
        VALUE(rv_message) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_HS_REWORK IMPLEMENTATION.


  METHOD save_rework.

    DATA: lt_reworkprod TYPE TABLE OF zdt_reworkprod,
          ls_rework     TYPE zdt_reworkprod,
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

    IF is_request-plant IS INITIAL.
      rv_message = 'Plant is required'.
      RETURN.
    ENDIF.

    IF is_request-materialdocument IS INITIAL.
      rv_message = 'Material Document is required'.
      RETURN.
    ENDIF.

    IF is_request-inspectionlot IS INITIAL.
      rv_message = 'Inspection Lot is required'.
      RETURN.
    ENDIF.

    APPEND VALUE #(
      uiid             = lv_uiid
      plant            = is_request-plant
      productionorder  = is_request-productionorder
      inspectionlot    = is_request-inspectionlot
      product          = is_request-product
      productdesc      = is_request-productdesc
      reworkqty        = is_request-reworkqty
      uom              = is_request-uom
      storageloc       = is_request-storageloc
      reworkdate       = is_request-reworkdate
      materialdocument = is_request-materialdocument
      createdat        = lv_timestamp
      createdby        = lv_user
      lastchangedby    = lv_user
      lastchangedat    = lv_timestamp
    ) TO lt_reworkprod.

    READ TABLE lt_reworkprod
      INDEX 1
      INTO ls_rework.

    IF sy-subrc <> 0.
      rv_message = 'Rework Prod data could not be prepared'.
      RETURN.
    ENDIF.

    INSERT zdt_reworkprod
      FROM @ls_rework.

    IF sy-subrc <> 0.
      rv_message = 'Rework Prod entry could not be saved'.
      RETURN.
    ENDIF.

    COMMIT WORK AND WAIT.

    ev_success = abap_true.

    rv_message =
      |Success - Material Document: { is_request-materialdocument }|.

  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: wa_req     TYPE ty_reworkprod_request,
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

    DATA(lv_result_msg) = save_rework(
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
