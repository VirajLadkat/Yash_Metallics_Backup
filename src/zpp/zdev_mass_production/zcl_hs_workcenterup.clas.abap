CLASS zcl_hs_workcenterup DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    "---------------------------------------
    " Row Structure (Component)
    "---------------------------------------
    TYPES: BEGIN OF ty_cbo_row,
             srno1           TYPE string,
             material1       TYPE string,
             plant1          TYPE string,
             operation1      TYPE string,
             workcenter1     TYPE string,
             productionline1 TYPE string,
             loadunloadtime1 TYPE string,
             cycletime1      TYPE string,
             uom1            TYPE string,
           END OF ty_cbo_row.

    TYPES tt_cbo_row TYPE STANDARD TABLE OF ty_cbo_row WITH EMPTY KEY.

    "---------------------------------------
    " Request Payload
    "---------------------------------------
    TYPES: BEGIN OF ty_cbo_request,
             to_cbo TYPE tt_cbo_row,
           END OF ty_cbo_request.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_WORKCENTERUP IMPLEMENTATION.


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

        DATA: ls_req TYPE ty_cbo_request.

        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

        "---------------------------------------
        " Basic validation
        "---------------------------------------
        IF lines( ls_req-to_cbo ) = 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'At least one CBO row is required' ).
          RETURN.
        ENDIF.

        "---------------------------------------
        " Generate UUID (shared for this batch)
        "---------------------------------------
        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        "---------------------------------------
        " Determine next serial number
        "---------------------------------------



        "---------------------------------------
        " Save Rows
        "---------------------------------------
        DATA: ls_cbo TYPE zdt_cbo1.

        LOOP AT ls_req-to_cbo INTO DATA(ls_req_row).

          CLEAR ls_cbo.
          ls_cbo-uiid  = lv_uuid.
          ls_cbo-srno  = ls_req_row-srno1.

          ls_cbo-material       = ls_req_row-material1.
          ls_cbo-plant          = ls_req_row-plant1.
          ls_cbo-operation      = ls_req_row-operation1.
          ls_cbo-workcenter     = ls_req_row-workcenter1.
          ls_cbo-productionline = ls_req_row-productionline1.
          ls_cbo-loadunloadtime = ls_req_row-loadunloadtime1.

          ls_cbo-cycletime  = ls_req_row-cycletime1.
          ls_cbo-uom        = ls_req_row-uom1.

          ls_cbo-createdby     = sy-uname.
          ls_cbo-lastchangedby = sy-uname.
          GET TIME STAMP FIELD ls_cbo-createdat.
          GET TIME STAMP FIELD ls_cbo-lastchangedat.

          MODIFY zdt_cbo1 FROM @ls_cbo.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text(
              |Failed to save CBO row { ls_cbo-srno }| ).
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
        response->set_text( |CBO data created Successfully.| ).

      CATCH cx_root INTO DATA(lx_error).

        "---------------------------------------
        " SERVER ERROR
        "---------------------------------------
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
