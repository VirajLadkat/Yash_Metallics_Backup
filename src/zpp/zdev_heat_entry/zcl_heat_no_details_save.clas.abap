*CLASS zcl_heat_no_details_save DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension.
*
*    "---------------------------------------
*    " Child Structure
*    "---------------------------------------
*    TYPES: BEGIN OF ty_heat_no_child,
*             serialno1           TYPE string,
*             chargemixcomponent1 TYPE string,
*             cmixcompdesc1       TYPE string,
*             componentqty1       TYPE string,
*             componentunit1      TYPE string,
*             storagelocation  type string,
*           END OF ty_heat_no_child.
*
*    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
*      WITH NON-UNIQUE KEY serialno1 chargemixcomponent1.
*
*    "---------------------------------------
*    " Parent Structure (Request Payload)
*    "---------------------------------------
*    TYPES: BEGIN OF ty_heat_no_details,
*             productionorderno1   TYPE string,
*             date1                TYPE string,
*             plant1               TYPE string,
*             material1            TYPE string,
*             heatqty1             TYPE string,
*             units1               TYPE string,
*             heatunitconsumption1 TYPE string,
*             heatno1              TYPE string,
*             user1                TYPE string,
*             time1                TYPE string,
*             shift1               TYPE string,
*             storagelocation  type string,
*             IsHeatNoConfirmed  type string,
*             _childd               TYPE tt_heat_no_child,
*           END OF ty_heat_no_details.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*
*ENDCLASS.
*
*
*
*CLASS ZCL_HEAT_NO_DETAILS_SAVE IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA: lv_error_msg TYPE string.
*
*    "---------------------------------------
*    " Headers (CORS)
*    "---------------------------------------
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Origin'
*      i_value = '*' ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Credentials'
*      i_value = 'true' ).
*    TRY.
*
*        "---------------------------------------
*        " Read JSON Payload
*        "---------------------------------------
*        DATA(lv_body) = request->get_text( ).
*
*        DATA:ls_req  TYPE ty_heat_no_details.
*
*        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).
*
*        "---------------------------------------
*        " Generate UUID (Parent)
*        "---------------------------------------
*        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
*
*        "---------------------------------------
*        " Save Parent Data
*        "---------------------------------------
*        DATA: ls_parent TYPE zdt_heat_n_dtls.
*
*        ls_parent-client               = sy-mandt.
*        ls_parent-uuid                 = lv_uuid.
*        ls_parent-plant1               = ls_req-plant1.
*        ls_parent-productionorderno1   = ls_req-productionorderno1.
*        ls_parent-date1                = ls_req-date1.
*        ls_parent-material1            = ls_req-material1.
*        ls_parent-heatqty1             = ls_req-heatqty1.
*        ls_parent-units1               = ls_req-units1.
*        ls_parent-heatunitconsumption1 = ls_req-heatunitconsumption1.
*        ls_parent-heatno1              = ls_req-heatno1.
*        ls_parent-user1                = ls_req-user1.
*        ls_parent-time1                = ls_req-time1.
*        ls_parent-shift1               = ls_req-shift1.
*        ls_parent-storagelocation      = ls_req-storagelocation.
*        ls_parent-isheatnoconfirmed      = ls_req-isheatnoconfirmed.
*
*        "Audit
*        ls_parent-createdby = sy-uname.
*        GET TIME STAMP FIELD ls_parent-createdat.
*
*        MODIFY zdt_heat_n_dtls FROM @ls_parent.
*
*        IF sy-subrc <> 0.
*          response->set_status( i_code = 400 ).
*          response->set_text( 'Failed to save parent data' ).
*          RETURN.
*        ENDIF.
*
*        "---------------------------------------
*        " Save Child Data
*        "---------------------------------------
*        DATA: ls_child TYPE zdt_heat_n_chds.
*
*        LOOP AT ls_req-_childd INTO DATA(ls_req_child).
*
*          CLEAR ls_child.
*
*          ls_child-client = sy-mandt.
*
*          "Link with parent
*          ls_child-uuid = lv_uuid.
*
*          "Generate child UUID
*          ls_child-cuuid = cl_system_uuid=>create_uuid_x16_static( ).
*
*          ls_child-serialno1           = ls_req_child-serialno1.
*          ls_child-chargemixcomponent1 = ls_req_child-chargemixcomponent1.
*          ls_child-cmixcompdesc1       = ls_req_child-cmixcompdesc1.
*          ls_child-componentqty1       = ls_req_child-componentqty1.
*          ls_child-componentunit1      = ls_req_child-componentunit1.
*          ls_child-storagelocation     = ls_req-storagelocation.
*          ls_child-created_by = sy-uname.
*          GET TIME STAMP FIELD ls_child-created_at.
*
*          MODIFY zdt_heat_n_chds FROM @ls_child.
*
*          IF sy-subrc <> 0.
*            response->set_status( i_code = 400 ).
*            response->set_text(
*              |Failed to save child data at serial no { ls_req_child-serialno1 }| ).
*            RETURN.
*          ENDIF.
*
*        ENDLOOP.
*
*        "---------------------------------------
*        " Commit
*        "---------------------------------------
*        COMMIT WORK.
*
*        "---------------------------------------
*        " SUCCESS RESPONSE ✅
*        "---------------------------------------
*        response->set_status( i_code = 201 ).
*        response->set_text( |Heat No { ls_req-heatno1 } created successfully | ).
*
*      CATCH cx_root INTO DATA(lx_error).
*
*        "---------------------------------------
*        " SERVER ERROR ✅
*        "---------------------------------------
*        response->set_status( i_code = 500 ).
*        response->set_text( lx_error->get_text( ) ).
*    ENDTRY.
*
*  ENDMETHOD.
*ENDCLASS.

*CLASS zcl_heat_no_details_save DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension.
*
*
*    "---------------------------------------
*    " Child Structure
*    "---------------------------------------
*    TYPES: BEGIN OF ty_heat_no_child,
*             serialno1           TYPE string,
*             chargemixcomponent1 TYPE string,
*             cmixcompdesc1       TYPE string,
*             componentqty1       TYPE string,
*             componentunit1      TYPE string,
*             storagelocation     TYPE string,
*           END OF ty_heat_no_child.
*
*    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
*      WITH NON-UNIQUE KEY serialno1 chargemixcomponent1.
*
*    "---------------------------------------
*    " Parent Structure (Request Payload)
*    "---------------------------------------
*    TYPES: BEGIN OF ty_heat_no_details,
*             productionorderno1   TYPE string,
*             date1                TYPE string,
*             plant1               TYPE string,
*             material1            TYPE string,
*             heatqty1             TYPE string,
*             units1               TYPE string,
*             heatunitconsumption1 TYPE string,
*             heatno1              TYPE string,
*             user1                TYPE string,
*             time1                TYPE string,
*             shift1               TYPE string,
*             storagelocation      TYPE string,
*             isheatnoconfirmed    TYPE string,
*             _childd              TYPE tt_heat_no_child,
*           END OF ty_heat_no_details.
*
*    "---------------------------------------
*    " Patch Payload (Confirm request body)
*    "---------------------------------------
*    TYPES: BEGIN OF ty_confirm_request,
*             isheatnoconfirmed TYPE string,
*           END OF ty_confirm_request.
*
** TEST
*    DATA: lv_error_msg     TYPE string,
*          lv_pir_number    TYPE string,
*          lv_msg_text      TYPE string,
*          lv_formatted_msg TYPE string.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*
*ENDCLASS.
*
*
*
*CLASS zcl_heat_no_details_save IMPLEMENTATION.
*
*
*METHOD if_http_service_extension~handle_request.
*
*    DATA: lv_error_msg TYPE string.
*
*    "---------------------------------------
*    " Headers (CORS)
*    "---------------------------------------
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Origin'
*      i_value = '*' ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Credentials'
*      i_value = 'true' ).
*
*    "---------------------------------------
*    " Route by HTTP method (compared as plain string
*    " to avoid depending on any interface-specific
*    " constant that may not exist on this class)
*    "  POST  -> existing create/save logic
*    "  PATCH -> confirm logic (select by Heatno1 -> get UUID -> update)
*    "---------------------------------------
*    DATA(lv_method) = request->get_method( ).
*
*    IF lv_method = 'PATCH'.
*
*      "=======================================================
*      " CONFIRM FLOW (PATCH)
*      "=======================================================
*      TRY.
*
*          "---------------------------------------
*          " Read query parameters
*          " (get_form_field also returns URL query
*          " string parameters, not only body form data)
*          "---------------------------------------
*          DATA(lv_heat)  = request->get_form_field( i_name = 'heatno1' ).
*          DATA(lv_orderno1) = request->get_form_field( i_name = 'productionorderno1' ).
*
*          IF lv_heat IS INITIAL.
*            response->set_status( i_code = 400 ).
*            response->set_text( 'Heatno1 is required' ).
*            RETURN.
*          ENDIF.
*
*          "---------------------------------------
*          " Read JSON body -> IsHeatNoConfirmed flag
*          "---------------------------------------
*          DATA(lv_body) = request->get_text( ).
*          DATA: ls_confirm TYPE ty_confirm_request.
*
*          IF lv_body IS NOT INITIAL.
*            xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_confirm ) ).
*          ENDIF.
*
*          DATA(lv_confirmed) = xsdbool( ls_confirm-isheatnoconfirmed = 'true'
*                                     OR ls_confirm-isheatnoconfirmed = abap_true ).
*
*          IF lv_confirmed = abap_true.
*
*            "-----------------------------------------------------
*            " Step 1: SELECT to find the UUID against this Heatno1
*            "-----------------------------------------------------
*            SELECT SINGLE uuid, isheatnoconfirmed
*              FROM zdt_heat_no_dtlp
*              WHERE heatno1            = @lv_heat
*                AND productionorderno1 = @lv_orderno1
*              INTO @DATA(ls_found).
*
*            IF sy-subrc <> 0.
*              response->set_status( i_code = 404 ).
*              response->set_text(
*                |No record found for Heat No { lv_heat } / Order { lv_orderno1 }| ).
*              RETURN.
*            ENDIF.
*
*            "-----------------------------------------------------
*            " Step 2: UPDATE confirm flag using the resolved UUID
*            "-----------------------------------------------------
*            GET TIME STAMP FIELD DATA(lv_confirm_ts).
*
*            UPDATE zdt_heat_no_dtlp
*               SET isheatnoconfirmed = @abap_true,
*                   lastchangedby     = @sy-uname,
*                   lastchangedat     = @lv_confirm_ts
*             WHERE uuid = @ls_found-uuid.
*
*            IF sy-subrc <> 0.
*              response->set_status( i_code = 400 ).
*              response->set_text( 'Failed to confirm Heat No' ).
*              RETURN.
*            ENDIF.
*
*            COMMIT WORK.
*
*            response->set_status( i_code = 200 ).
*            response->set_text(
*              |Heat No { lv_heat } confirmed successfully| ).
*
*          ELSE.
*
*            "-----------------------------------------------------
*            " IsHeatNoConfirmed = false -> nothing to confirm,
*            " leave existing records untouched.
*            "-----------------------------------------------------
*            response->set_status( i_code = 200 ).
*            response->set_text( 'No confirmation action requested' ).
*
*          ENDIF.
*
*        CATCH cx_root INTO DATA(lx_confirm_error).
*          response->set_status( i_code = 500 ).
*          response->set_text( lx_confirm_error->get_text( ) ).
*      ENDTRY.
*
*      RETURN.
*
*    ENDIF.
*
*    "===========================================================
*    " CREATE FLOW (POST / everything else - unchanged)
*    "===========================================================
*    TRY.
*
*        "---------------------------------------
*        " Read JSON Payload
*        "---------------------------------------
*        DATA(lv_create_body) = request->get_text( ).
*
*        DATA:ls_req  TYPE ty_heat_no_details.
*
*        xco_cp_json=>data->from_string( lv_create_body )->write_to( REF #( ls_req ) ).
*
*        "---------------------------------------
*        " Generate UUID (Parent)
*        "---------------------------------------
*        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
*
*        "---------------------------------------
*        " Save Parent Data
*        "---------------------------------------
*        DATA: ls_parent TYPE zdt_heat_no_dtlp.
*
*        ls_parent-client               = sy-mandt.
*        ls_parent-uuid                 = lv_uuid.
*        ls_parent-plant1               = ls_req-plant1.
*        ls_parent-productionorderno1   = ls_req-productionorderno1.
*        ls_parent-date1                = ls_req-date1.
*        ls_parent-material1            = ls_req-material1.
*        ls_parent-heatqty1             = ls_req-heatqty1.
*        ls_parent-units1               = ls_req-units1.
*        ls_parent-heatunitconsumption1 = ls_req-heatunitconsumption1.
*        ls_parent-heatno1              = ls_req-heatno1.
*        ls_parent-user1                = ls_req-user1.
*        ls_parent-time1                = ls_req-time1.
*        ls_parent-shift1               = ls_req-shift1.
*        ls_parent-storagelocation      = ls_req-storagelocation.
*        ls_parent-isheatnoconfirmed    = ls_req-isheatnoconfirmed.
*
*        "Audit
*        ls_parent-createdby = sy-uname.
*        GET TIME STAMP FIELD ls_parent-createdat.
*
*        MODIFY zdt_heat_no_dtlp FROM @ls_parent.
*
*        IF sy-subrc <> 0.
*          response->set_status( i_code = 400 ).
*          response->set_text( 'Failed to save parent data' ).
*          RETURN.
*        ENDIF.
*
*        "---------------------------------------
*        " Save Child Data
*        "---------------------------------------
*        DATA: ls_child TYPE zdt_heat_no_chdp.
*
*        LOOP AT ls_req-_childd INTO DATA(ls_req_child).
*
*          CLEAR ls_child.
*
*          ls_child-client = sy-mandt.
*
*          "Link with parent
*          ls_child-uuid = lv_uuid.
*
*          "Generate child UUID
*          ls_child-cuuid = cl_system_uuid=>create_uuid_x16_static( ).
*
*          ls_child-serialno1           = ls_req_child-serialno1.
*          ls_child-chargemixcomponent1 = ls_req_child-chargemixcomponent1.
*          ls_child-cmixcompdesc1       = ls_req_child-cmixcompdesc1.
*          ls_child-componentqty1       = ls_req_child-componentqty1.
*          ls_child-componentunit1      = ls_req_child-componentunit1.
*          ls_child-storagelocation     = ls_req-storagelocation.
*          ls_child-created_by = sy-uname.
*          GET TIME STAMP FIELD ls_child-created_at.
*
*          MODIFY zdt_heat_no_chdp FROM @ls_child.
*
*          IF sy-subrc <> 0.
*            response->set_status( i_code = 400 ).
*            response->set_text(
*              |Failed to save child data at serial no { ls_req_child-serialno1 }| ).
*            RETURN.
*          ENDIF.
*
*        ENDLOOP.
*
*        "---------------------------------------
*        " Commit
*        "---------------------------------------
*        COMMIT WORK.
*
*        "---------------------------------------
*        " SUCCESS RESPONSE
*        "---------------------------------------
*        response->set_status( i_code = 201 ).
*        response->set_text( |Heat No { ls_req-heatno1 } created successfully | ).
*
*      CATCH cx_root INTO DATA(lx_error).
*
*        "---------------------------------------
*        " SERVER ERROR
*        "---------------------------------------
*        response->set_status( i_code = 500 ).
*        response->set_text( lx_error->get_text( ) ).
*    ENDTRY.
*
*  ENDMETHOD.
*
*
*
*ENDCLASS.

CLASS zcl_heat_no_details_save DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    "---------------------------------------
    " Child Structure
    "---------------------------------------
    TYPES: BEGIN OF ty_heat_no_child,
             serialno1           TYPE string,
             chargemixcomponent1 TYPE string,
             cmixcompdesc1       TYPE string,
             componentqty1       TYPE string,
             componentunit1      TYPE string,
             storagelocation     TYPE string,
           END OF ty_heat_no_child.

    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
      WITH NON-UNIQUE KEY serialno1 chargemixcomponent1.

    "---------------------------------------
    " Parent Structure (Create Payload - POST)
    "---------------------------------------
    TYPES: BEGIN OF ty_heat_no_details,
             productionorderno1   TYPE string,
             date1                TYPE string,
             plant1               TYPE string,
             material1            TYPE string,
             heatqty1             TYPE string,
             units1               TYPE string,
             heatunitconsumption1 TYPE string,
             heatno1              TYPE string,
             user1                TYPE string,
             time1                TYPE string,
             shift1               TYPE string,
             storagelocation      TYPE string,
             isheatnoconfirmed    TYPE string,
             furnace              TYPE string,
             shiftcode            TYPE string,
             temprature1          TYPE string,
             temprature2          TYPE string,
             temprature3          TYPE string,
             temprature4          TYPE string,
             cuptemp              TYPE string,
             cereading            TYPE string,
             creading             TYPE string,
             sireading            TYPE string,
             shortquantity        TYPE string,
             boxweight TYPE string,
             castingweight TYPE string,
             cavity TYPE string,
             _childd              TYPE tt_heat_no_child,
           END OF ty_heat_no_details.

    "---------------------------------------
    " Confirm Payload (PATCH body) - matches actual traffic:
    " {"heatno1": "HT5", "Isheatnoconfirmed": true}
    "---------------------------------------
    TYPES: BEGIN OF ty_confirm_request,
             heatno1           TYPE string,
             isheatnoconfirmed TYPE string,
           END OF ty_confirm_request.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_HEAT_NO_DETAILS_SAVE IMPLEMENTATION.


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

    DATA(lv_method) = request->get_method( ).
*
*IF lv_method = 'PATCH'.
*
*  TRY.
*
*      DATA(lv_uuid_str) = request->get_form_field( i_name = 'UUID' ).
*
*      IF lv_uuid_str IS INITIAL.
*        response->set_status( i_code = 400 ).
*        response->set_text( 'UUID is required' ).
*        RETURN.
*      ENDIF.
*
*      DATA(lv_body) = request->get_text( ).
*
*      DATA: ls_confirm TYPE ty_confirm_request.
*
*      IF lv_body IS INITIAL.
*        response->set_status( i_code = 400 ).
*        response->set_text( 'Request body is empty' ).
*        RETURN.
*      ENDIF.
*
*      xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_confirm ) ).
*
*      DATA(lv_confirmed) = xsdbool( ls_confirm-isheatnoconfirmed = 'true'
*                                 OR ls_confirm-isheatnoconfirmed = abap_true ).
*
*      IF lv_confirmed = abap_false.
*        response->set_status( i_code = 200 ).
*        response->set_text( 'No confirmation action requested' ).
*        RETURN.
*      ENDIF.
*
*      "---------------------------------------
*      " Convert UUID string -> raw16
*      "---------------------------------------
*      DATA: lv_uuid_hex TYPE string,
*            lv_uuid_x   TYPE sysuuid_x16.
*
*      lv_uuid_hex = lv_uuid_str.
*      REPLACE ALL OCCURRENCES OF '-' IN lv_uuid_hex WITH ''.
*
*      TRY.
*          lv_uuid_x = lv_uuid_hex.
*        CATCH cx_sy_conversion_no_number.
*          response->set_status( i_code = 400 ).
*          response->set_text( |Invalid UUID format: { lv_uuid_str }| ).
*          RETURN.
*      ENDTRY.
*
*      SELECT SINGLE isheatnoconfirmed
*        FROM zdt_heat_no_dtlp
*        WHERE uuid = @lv_uuid_x
*        INTO @DATA(lv_already_confirmed).
*
*      IF sy-subrc <> 0.
*        response->set_status( i_code = 404 ).
*        response->set_text( |No record found for UUID { lv_uuid_str }| ).
*        RETURN.
*      ENDIF.
*
*      IF lv_already_confirmed = abap_true.
*        response->set_status( i_code = 200 ).
*        response->set_text(
*          |Heat No { ls_confirm-heatno1 } is already confirmed| ).
*        RETURN.
*      ENDIF.
*
*      GET TIME STAMP FIELD DATA(lv_confirm_ts).
*
*      UPDATE zdt_heat_no_dtlp
*         SET isheatnoconfirmed = @abap_true,
*             lastchangedby     = @sy-uname,
*             lastchangedat     = @lv_confirm_ts
*       WHERE uuid = @lv_uuid_x.
*
*      IF sy-subrc <> 0.
*        response->set_status( i_code = 400 ).
*        response->set_text( 'Failed to confirm Heat No' ).
*        RETURN.
*      ENDIF.
*
*      COMMIT WORK.
*
*      response->set_status( i_code = 200 ).
*      response->set_text(
*        |Heat No { ls_confirm-heatno1 } confirmed successfully| ).
*
*    CATCH cx_root INTO DATA(lx_confirm_error).
*      response->set_status( i_code = 500 ).
*      response->set_text( lx_confirm_error->get_text( ) ).
*  ENDTRY.
*
*  RETURN.
*
*ENDIF.


IF lv_method = 'PATCH'.

  TRY.

      "---------------------------------------
      " Read UUID from URL
      "---------------------------------------
      DATA: lv_uuid_c36 TYPE sysuuid_c36,
            lv_uuid_x16 TYPE sysuuid_x16.

      lv_uuid_c36 = request->get_form_field( i_name = 'UUID' ).

      IF lv_uuid_c36 IS INITIAL.
        response->set_status( i_code = 400 ).
        response->set_text( 'UUID is required' ).
        RETURN.
      ENDIF.

      "---------------------------------------
      " Convert UUID C36 -> X16
      "---------------------------------------
      TRY.

          cl_system_uuid=>convert_uuid_c36_static(
            EXPORTING
              uuid     = lv_uuid_c36
            IMPORTING
              uuid_x16 = lv_uuid_x16 ).

        CATCH cx_uuid_error INTO DATA(lx_uuid).

          response->set_status( i_code = 400 ).
          response->set_text( |Invalid UUID : { lv_uuid_c36 }| ).
          RETURN.

      ENDTRY.

      "---------------------------------------
      " Read JSON body
      "---------------------------------------
      DATA(lv_body) = request->get_text( ).

      DATA ls_confirm TYPE ty_confirm_request.

      IF lv_body IS NOT INITIAL.
        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_confirm ) ).
      ENDIF.

      IF xsdbool(
            ls_confirm-isheatnoconfirmed = 'true'
         OR ls_confirm-isheatnoconfirmed = abap_true ) = abap_false.

        response->set_status( i_code = 200 ).
        response->set_text( 'No confirmation requested' ).
        RETURN.

      ENDIF.

      "---------------------------------------
      " Update directly
      "---------------------------------------
      GET TIME STAMP FIELD DATA(lv_ts).

      UPDATE zdt_heat_no_dtlp
         SET isheatnoconfirmed = @abap_true,
             lastchangedby     = @sy-uname,
             lastchangedat     = @lv_ts
       WHERE uuid = @lv_uuid_x16.

      IF sy-dbcnt = 0.

        response->set_status( i_code = 404 ).
        response->set_text(
          |No record found for UUID { lv_uuid_c36 }| ).
        RETURN.

      ENDIF.

      COMMIT WORK.

      response->set_status( i_code = 200 ).
      response->set_text( 'Heat No confirmed successfully' ).

    CATCH cx_root INTO DATA(lx_error).

      response->set_status( i_code = 500 ).
      response->set_text( lx_error->get_text( ) ).

  ENDTRY.

  RETURN.

ENDIF.



    "===========================================================
    " CREATE FLOW (POST) — unchanged
    "===========================================================
    TRY.

        DATA(lv_create_body) = request->get_text( ).
        DATA: ls_req TYPE ty_heat_no_details.

        xco_cp_json=>data->from_string( lv_create_body )->write_to( REF #( ls_req ) ).

        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        DATA: ls_parent TYPE zdt_heat_no_dtlp.

        ls_parent-client               = sy-mandt.
        ls_parent-uuid                 = lv_uuid.
        ls_parent-plant1               = ls_req-plant1.
        ls_parent-productionorderno1   = ls_req-productionorderno1.
        ls_parent-date1                = ls_req-date1.
        ls_parent-material1            = ls_req-material1.
        ls_parent-heatqty1             = ls_req-heatqty1.
        ls_parent-units1               = ls_req-units1.
        ls_parent-heatunitconsumption1 = ls_req-heatunitconsumption1.
        ls_parent-heatno1              = ls_req-heatno1.
        ls_parent-user1                = ls_req-user1.
        ls_parent-time1                = ls_req-time1.
        ls_parent-shift1               = ls_req-shift1.
        ls_parent-storagelocation      = ls_req-storagelocation.
        ls_parent-isheatnoconfirmed    = ls_req-isheatnoconfirmed.
        ls_parent-furnace = ls_req-furnace.
        ls_parent-shiftcode = ls_req-shiftcode.
        ls_parent-temprature1 = ls_req-temprature1.
        ls_parent-temprature2          = ls_req-temprature2.
        ls_parent-temprature3          = ls_req-temprature3.
        ls_parent-temprature4          = ls_req-temprature4.
        ls_parent-cuptemp              = ls_req-cuptemp.
        ls_parent-cereading            = ls_req-cereading.
        ls_parent-creading             = ls_req-creading.
        ls_parent-sireading            = ls_req-sireading.
        ls_parent-shortquantity        = ls_req-shortquantity.
        ls_parent-boxweight        = ls_req-boxweight.
        ls_parent-castingweight        = ls_req-castingweight.
        ls_parent-cavity        = ls_req-cavity.

        ls_parent-createdby = sy-uname.
        GET TIME STAMP FIELD ls_parent-createdat.

        MODIFY zdt_heat_no_dtlp FROM @ls_parent.

        IF sy-subrc <> 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'Failed to save parent data' ).
          RETURN.
        ENDIF.

        DATA: ls_child TYPE zdt_heat_no_chdp.

        LOOP AT ls_req-_childd INTO DATA(ls_req_child).

          CLEAR ls_child.
          ls_child-client               = sy-mandt.
          ls_child-uuid                 = lv_uuid.
          ls_child-cuuid                = cl_system_uuid=>create_uuid_x16_static( ).
          ls_child-serialno1            = ls_req_child-serialno1.
          ls_child-chargemixcomponent1  = ls_req_child-chargemixcomponent1.
          ls_child-cmixcompdesc1        = ls_req_child-cmixcompdesc1.
          ls_child-componentqty1        = ls_req_child-componentqty1.
          ls_child-componentunit1       = ls_req_child-componentunit1.
          ls_child-storagelocation      = ls_req-storagelocation.
          ls_child-created_by           = sy-uname.
          GET TIME STAMP FIELD ls_child-created_at.

          MODIFY zdt_heat_no_chdp FROM @ls_child.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text(
              |Failed to save child data at serial no { ls_req_child-serialno1 }| ).
            RETURN.
          ENDIF.

        ENDLOOP.

        COMMIT WORK.

        response->set_status( i_code = 201 ).
        response->set_text( |Heat No { ls_req-heatno1 } created successfully | ).

      CATCH cx_root INTO lx_error.
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
