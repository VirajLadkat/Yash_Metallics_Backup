CLASS zcl_hs_shifttimeup DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    "---------------------------------------
    " Row Structure (Component)
    "---------------------------------------
    TYPES: BEGIN OF ty_shift_row,
             plant1      TYPE string,
             workcenter1 TYPE string,
             shifttime1  TYPE string,
             uom1        TYPE string,
           END OF ty_shift_row.

    TYPES tt_shift_row TYPE STANDARD TABLE OF ty_shift_row WITH EMPTY KEY.

    "---------------------------------------
    " Request Payload
    " NOTE: field name must match the JSON key sent by the
    " UI5 app -> { to_cbo: [ {...}, {...} ] }
    "---------------------------------------
    TYPES: BEGIN OF ty_shift_request,
             to_cbo TYPE tt_shift_row,
           END OF ty_shift_request.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_SHIFTTIMEUP IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    "---------------------------------------
    " Headers (CORS)
    "---------------------------------------
    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    TRY.

        "---------------------------------------
        " Read JSON Payload
        "---------------------------------------
        DATA(lv_body) = request->get_text( ).

        DATA: ls_req TYPE ty_shift_request.

        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

        "---------------------------------------
        " Basic validation
        "---------------------------------------
        IF lines( ls_req-to_cbo ) = 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'At least one Shift Time row is required' ).
          RETURN.
        ENDIF.

        "---------------------------------------
        " Save Rows
        "---------------------------------------
        DATA: ls_shift TYPE zdt_cbo2.
        DATA: lv_srno  TYPE i VALUE 0.

        LOOP AT ls_req-to_cbo INTO DATA(ls_req_row).

          CLEAR ls_shift.

          "Generate unique UUID per row (only key besides client)
          ls_shift-uiid = cl_system_uuid=>create_uuid_x16_static( ).

          ls_shift-plant      = ls_req_row-plant1.
          ls_shift-workcenter = ls_req_row-workcenter1.
          ls_shift-shifttime  = ls_req_row-shifttime1.
          ls_shift-uom        = ls_req_row-uom1.

          ls_shift-createdby     = sy-uname.
          ls_shift-lastchangedby = sy-uname.
          GET TIME STAMP FIELD ls_shift-createdat.
          GET TIME STAMP FIELD ls_shift-lastchangedat.

          MODIFY zdt_cbo2 FROM @ls_shift.

          lv_srno = lv_srno + 1.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text(
              |Failed to save Shift Time row { lv_srno }| ).
            RETURN.
          ENDIF.

        ENDLOOP.

        "---------------------------------------
        " Commit
        "---------------------------------------
        COMMIT WORK.

        "---------------------------------------
        " SUCCESS RESPONSE
        "---------------------------------------
        response->set_status( i_code = 201 ).
        response->set_text( |Shift Time data created Successfully.| ).

      CATCH cx_root INTO DATA(lx_error).

        "---------------------------------------
        " SERVER ERROR
        "---------------------------------------
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
