CLASS zcl_cl_hs_supplierdts DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    "---------------------------------------
    " Row Structure (Component)
    "---------------------------------------
    TYPES: BEGIN OF ty_operation_row,
             ordertype1     TYPE string,
             operation1     TYPE string,
             operationtext1 TYPE string,
             plant1         TYPE string,
           END OF ty_operation_row.

    TYPES tt_operation_row TYPE STANDARD TABLE OF ty_operation_row WITH EMPTY KEY.

    "---------------------------------------
    " Request Payload
    " NOTE: field name must match the JSON key sent by the
    " UI5 app -> { to_cbo: [ {...}, {...} ] }
    "---------------------------------------
    TYPES: BEGIN OF ty_operation_request,
             to_cbo TYPE tt_operation_row,
           END OF ty_operation_request.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CL_HS_SUPPLIERDTS IMPLEMENTATION.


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

        DATA: ls_req TYPE ty_operation_request.

        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

        "---------------------------------------
        " Basic validation
        "---------------------------------------
        IF lines( ls_req-to_cbo ) = 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'At least one Operation row is required' ).
          RETURN.
        ENDIF.

        "---------------------------------------
        " Save Rows
        "---------------------------------------
        DATA: ls_cbo3 TYPE zdt_cbo3.
        DATA: lv_srno TYPE i VALUE 0.

        LOOP AT ls_req-to_cbo INTO DATA(ls_req_row).

          CLEAR ls_cbo3.

          "Generate unique UUID per row (only key besides client)
          ls_cbo3-uiid = cl_system_uuid=>create_uuid_x16_static( ).

          ls_cbo3-ordertype     = ls_req_row-ordertype1.
          ls_cbo3-operation     = ls_req_row-operation1.
          ls_cbo3-operationtext = ls_req_row-operationtext1.
          ls_cbo3-plant         = ls_req_row-plant1.

          ls_cbo3-createdby     = sy-uname.
          ls_cbo3-lastchangedby = sy-uname.
          GET TIME STAMP FIELD ls_cbo3-createdat.
          GET TIME STAMP FIELD ls_cbo3-lastchangedat.

          MODIFY zdt_cbo3 FROM @ls_cbo3.

          lv_srno = lv_srno + 1.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text(
              |Failed to save Operation row { lv_srno }| ).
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
        response->set_text( |Operation data created Successfully.| ).

      CATCH cx_root INTO DATA(lx_error).

        "---------------------------------------
        " SERVER ERROR
        "---------------------------------------
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
