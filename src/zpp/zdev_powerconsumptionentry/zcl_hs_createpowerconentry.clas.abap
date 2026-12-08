*CLASS zcl_hs_createpowerconentry DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*    INTERFACES if_http_service_extension.
*    INTERFACES if_oo_adt_classrun.
*
*    " Parent Table Structure ---
*    TYPES: BEGIN OF ty_powerconheader,
*             plant          TYPE string,
*             date1          TYPE string,
*             shift          TYPE string,
*             shiftcode      TYPE string,
*             initialreading TYPE string,
*             finalreading   TYPE string,
*             totalunit      TYPE string,
*             noofemp        TYPE string,
*             totalmanhr     TYPE string,
*           END OF ty_powerconheader.
*
*    "Child Table Structure
*    TYPES: BEGIN OF ty_furnaces,
*             plant    TYPE string,
*             date1    TYPE string,
*             shift    TYPE string,
*             furnaces TYPE string,
*           END OF ty_furnaces.
*
*    "Deep Payload Mapping Structure
*    TYPES: BEGIN OF ty_deep_req,
*             header   TYPE ty_powerconheader,
*             furnaces TYPE STANDARD TABLE OF ty_furnaces WITH EMPTY KEY,
*           END OF ty_deep_req.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS zcl_hs_createpowerconentry IMPLEMENTATION.
*
*  METHOD if_http_service_extension~handle_request.
*
*    " 1. Set standard CORS Handling configuration
*    response->set_header_field( i_name = 'Access-Control-Allow-Origin'      i_value = '*' ).
*    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*
*    IF request->get_method( ) = 'OPTIONS'.
*      response->set_status( i_code = 200 i_reason = 'OK' ).
*      RETURN.
*    ENDIF.
*
*    TRY.
*
*        DATA(lv_create_body) = request->get_text( ).
*        DATA: ls_powercon_req TYPE ty_deep_req.
*
*        xco_cp_json=>data->from_string( lv_create_body )->write_to( REF #( ls_powercon_req ) ).
*
*        DATA(lv_parent_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
*
*        DATA: ls_parent_db TYPE zdt_powercon_p.
*        DATA: lv_timestamp TYPE timestampl.
*        GET TIME STAMP FIELD lv_timestamp.
*
*        ls_parent_db-client         = sy-mandt.
*        ls_parent_db-uuid           = lv_parent_uuid.
*        ls_parent_db-plant          = ls_powercon_req-header-plant.
*        ls_parent_db-date1          = ls_powercon_req-header-date1.
*        ls_parent_db-shift          = ls_powercon_req-header-shift.
*        ls_parent_db-shiftcode      = ls_powercon_req-header-shiftcode.
*        ls_parent_db-initialreading = ls_powercon_req-header-initialreading.
*        ls_parent_db-finalreading   = ls_powercon_req-header-finalreading.
*        ls_parent_db-totalunit      = ls_powercon_req-header-totalunit.
*        ls_parent_db-noofemp        = ls_powercon_req-header-noofemp.
*        ls_parent_db-totalmanhr     = ls_powercon_req-header-totalmanhr.
*        ls_parent_db-createdby      = sy-uname.
*        ls_parent_db-createdat      = lv_timestamp.
*
*        INSERT zdt_powercon_p FROM @ls_parent_db.
*        IF sy-subrc <> 0.
*          response->set_status( i_code = 400 ).
*          response->set_text( 'Failed to write record to parent table' ).
*          RETURN.
*        ENDIF.
*
*        DATA: ls_child_db TYPE zdt_powercon_c.
*
*        LOOP AT ls_powercon_req-furnaces INTO DATA(ls_req_child).
*          CLEAR ls_child_db.
*          ls_child_db-client    = sy-mandt.
**          ls_child_db-uuid      = cl_system_uuid=>create_uuid_x16_static( ).
*          ls_child_db-uuid = lv_parent_uuid.
*          ls_child_db-plant     = ls_req_child-plant.
*          ls_child_db-date1     = ls_req_child-date1.
*          ls_child_db-shift     = ls_req_child-shift.
*          ls_child_db-furnace   = ls_req_child-furnaces.
*          ls_child_db-createdby = sy-uname.
*          ls_child_db-createdat = lv_timestamp.
*
*          INSERT zdt_powercon_c FROM @ls_child_db.
*          IF sy-subrc <> 0.
*            response->set_status( i_code = 400 ).
*            response->set_text( |Failed to write child component data at plant node: { ls_req_child-plant }| ).
*            RETURN.
*          ENDIF.
*        ENDLOOP.
*
*
*        " 7. Push modifications out to database tables
*        COMMIT WORK.
*        response->set_status( i_code = 201 ).
*        response->set_text( '{"status": "success", "message": "Power entry records saved successfully."}' ).
*
*      CATCH cx_uuid_error INTO DATA(lx_uuid_error).
*        response->set_status( i_code = 500 ).
*        response->set_text( |UUID generation failed: { lx_uuid_error->get_text( ) }| ).
*
*      CATCH cx_root INTO DATA(lx_error).
*        response->set_status( i_code = 500 ).
*        response->set_text( |Unexpected error: { lx_error->get_text( ) }| ).
*
*    ENDTRY.
*
*  ENDMETHOD.
*
*
*
*ENDCLASS.
CLASS zcl_hs_createpowerconentry DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.
    INTERFACES if_oo_adt_classrun.

    " Parent Table Structure
    TYPES: BEGIN OF ty_powerconheader,
             plant          TYPE string,
             date1          TYPE string,
             shift          TYPE string,
             shiftcode      TYPE string,
             initialreading TYPE string,
             finalreading   TYPE string,
             totalunit      TYPE string,
             noofemp        TYPE string,
             totalmanhr     TYPE string,
           END OF ty_powerconheader.

    " Child Table Structure
    TYPES: BEGIN OF ty_furnaces,
             plant    TYPE string,
             date1    TYPE string,
             shift    TYPE string,
             furnaces TYPE string,
           END OF ty_furnaces.

    " Deep Payload Request Structure
    TYPES: BEGIN OF ty_deep_req,
             action   TYPE string,
             header   TYPE ty_powerconheader,
             furnaces TYPE STANDARD TABLE OF ty_furnaces WITH EMPTY KEY,
           END OF ty_deep_req.

    " Response Structure for FETCH operations (Typed directly from DB fields to prevent type mismatch)
    TYPES: BEGIN OF ty_fetch_item,
             uuid           TYPE zdt_powercon_p-uuid,
             plant          TYPE zdt_powercon_p-plant,
             date1          TYPE zdt_powercon_p-date1,
             shift          TYPE zdt_powercon_p-shift,
             shiftcode      TYPE zdt_powercon_p-shiftcode,
             initialreading TYPE zdt_powercon_p-initialreading,
             finalreading   TYPE zdt_powercon_p-finalreading,
             totalunit      TYPE zdt_powercon_p-totalunit,
             noofemp        TYPE zdt_powercon_p-noofemp,
             totalmanhr     TYPE zdt_powercon_p-totalmanhr,
             furnace        TYPE zdt_powercon_c-furnace,
           END OF ty_fetch_item.

    TYPES ty_fetch_response TYPE STANDARD TABLE OF ty_fetch_item WITH EMPTY KEY.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_CREATEPOWERCONENTRY IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    " 1. Set standard CORS Handling configuration
    response->set_header_field( i_name = 'Access-Control-Allow-Origin'      i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    IF request->get_method( ) = 'OPTIONS'.
      response->set_status( i_code = 200 i_reason = 'OK' ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lv_req_body) = request->get_text( ).
        DATA: ls_powercon_req TYPE ty_deep_req.

        " Deserialize request JSON into deep structure
        xco_cp_json=>data->from_string( lv_req_body )->write_to( REF #( ls_powercon_req ) ).

        " ----------------------------------------------------------------------
        " ACTION: FETCH RECORDS
        " ----------------------------------------------------------------------
        IF ls_powercon_req-action = 'GET'.

          DATA: lt_report_data TYPE ty_fetch_response.

          " Cast filter string variables directly to DB column types
          DATA: lv_plant TYPE zdt_powercon_p-plant,
                lv_date1 TYPE zdt_powercon_p-date1.

          lv_plant = CONV #( ls_powercon_req-header-plant ).
          lv_date1 = CONV #( ls_powercon_req-header-date1 ).

          " Fetch header and child records using a LEFT OUTER JOIN
          SELECT FROM zdt_powercon_p AS p
            LEFT OUTER JOIN zdt_powercon_c AS c
              ON p~uuid = c~uuid
            FIELDS p~uuid,
                   p~plant,
                   p~date1,
                   p~shift,
                   p~shiftcode,
                   p~initialreading,
                   p~finalreading,
                   p~totalunit,
                   p~noofemp,
                   p~totalmanhr,
                   c~furnace
            WHERE ( @lv_plant IS INITIAL OR p~plant = @lv_plant )
              AND ( @lv_date1 IS INITIAL OR p~date1 = @lv_date1 )
            INTO CORRESPONDING FIELDS OF TABLE @lt_report_data.

          " Serialize result table to JSON string
          DATA(lv_json_response) = xco_cp_json=>data->from_abap( lt_report_data )->to_string( ).

          response->set_status( i_code = 200 ).
          response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
          response->set_text( lv_json_response ).
          RETURN.

        ENDIF.

        " ----------------------------------------------------------------------
        " ACTION: CREATE RECORD (DEFAULT PATH)
        " ----------------------------------------------------------------------
        DATA(lv_parent_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        DATA: ls_parent_db TYPE zdt_powercon_p,
              lv_timestamp TYPE timestampl.

        GET TIME STAMP FIELD lv_timestamp.

        ls_parent_db-client         = sy-mandt.
        ls_parent_db-uuid           = lv_parent_uuid.
        ls_parent_db-plant          = ls_powercon_req-header-plant.
        ls_parent_db-date1          = ls_powercon_req-header-date1.
        ls_parent_db-shift          = ls_powercon_req-header-shift.
        ls_parent_db-shiftcode      = ls_powercon_req-header-shiftcode.
        ls_parent_db-initialreading = ls_powercon_req-header-initialreading.
        ls_parent_db-finalreading   = ls_powercon_req-header-finalreading.
        ls_parent_db-totalunit      = ls_powercon_req-header-totalunit.
        ls_parent_db-noofemp        = ls_powercon_req-header-noofemp.
        ls_parent_db-totalmanhr     = ls_powercon_req-header-totalmanhr.
        ls_parent_db-createdby      = sy-uname.
        ls_parent_db-createdat      = lv_timestamp.

        INSERT zdt_powercon_p FROM @ls_parent_db.
        IF sy-subrc <> 0.
          response->set_status( i_code = 400 ).
          response->set_text( '{"status": "error", "message": "Failed to write record to parent table"}' ).
          RETURN.
        ENDIF.

        DATA: ls_child_db TYPE zdt_powercon_c.

        LOOP AT ls_powercon_req-furnaces INTO DATA(ls_req_child).
          CLEAR ls_child_db.
          ls_child_db-client    = sy-mandt.
          ls_child_db-uuid      = lv_parent_uuid.
          ls_child_db-plant     = ls_req_child-plant.
          ls_child_db-date1     = ls_req_child-date1.
          ls_child_db-shift     = ls_req_child-shift.
          ls_child_db-furnace   = ls_req_child-furnaces.
          ls_child_db-createdby = sy-uname.
          ls_child_db-createdat = lv_timestamp.

          INSERT zdt_powercon_c FROM @ls_child_db.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( |\{"status": "error", "message": "Failed to write child component data at plant node: { ls_req_child-plant }"\}| ).
            RETURN.
          ENDIF.
        ENDLOOP.

        COMMIT WORK.

        response->set_status( i_code = 201 ).
        response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        response->set_text( '{"status": "success", "message": "Power entry records saved successfully."}' ).

      CATCH cx_uuid_error INTO DATA(lx_uuid_error).
        response->set_status( i_code = 500 ).
        response->set_text( |\{"status": "error", "message": "UUID generation failed: { lx_uuid_error->get_text( ) }"\}| ).

      CATCH cx_root INTO DATA(lx_error).
        response->set_status( i_code = 500 ).
        response->set_text( |\{"status": "error", "message": "Unexpected error: { lx_error->get_text( ) }"\}| ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
