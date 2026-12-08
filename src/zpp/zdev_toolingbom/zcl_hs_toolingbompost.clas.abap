CLASS zcl_hs_toolingbompost DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    "---------------------------------------
    " Child Structure (Component)
    "---------------------------------------
    TYPES: BEGIN OF ty_component,
             bomno1               TYPE string,
             component1           TYPE string,
             componentdesc1       TYPE string,
             units1               TYPE string,
             baseqty1             TYPE string,
             numberofinsert1      TYPE string,
             toollifecuttingedge1 TYPE string,
             noofcuttingedge1     TYPE string,
             plant1               TYPE string,
             product1             TYPE string,
           END OF ty_component.

    TYPES tt_component TYPE STANDARD TABLE OF ty_component WITH EMPTY KEY.

    "---------------------------------------
    " Parent Structure (Request Payload)
    "---------------------------------------
    TYPES: BEGIN OF ty_tooling_request,
             product1               TYPE string,
             productdes1            TYPE string,
             plant1                 TYPE string,
             bomno1                 TYPE string,
             to_toolingbomcomponent TYPE tt_component,
           END OF ty_tooling_request.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_TOOLINGBOMPOST IMPLEMENTATION.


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

        DATA: lv_bomno TYPE zdt_toolingbom-bomno.

        SELECT MAX( bomno ) "#EC CI_NOWHERE
          FROM zdt_toolingbom
          INTO @lv_bomno.

        IF lv_bomno IS INITIAL.
          lv_bomno = 1.
        ELSE.
          lv_bomno = lv_bomno + 1.
        ENDIF.
        DATA: ls_req TYPE ty_tooling_request.

        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

        "---------------------------------------
        " Basic validation
        "---------------------------------------
        IF ls_req-product1 IS INITIAL.
          response->set_status( i_code = 400 ).
          response->set_text( 'Product is required' ).
          RETURN.
        ENDIF.

        IF ls_req-plant1 IS INITIAL.
          response->set_status( i_code = 400 ).
          response->set_text( 'Plant is required' ).
          RETURN.
        ENDIF.

        IF lines( ls_req-to_toolingbomcomponent ) = 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'At least one component is required' ).
          RETURN.
        ENDIF.

        "---------------------------------------
        " Generate UUID (Parent)
        "---------------------------------------
        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        "---------------------------------------
        " Save Parent Data
        "---------------------------------------
        DATA: ls_parent TYPE zdt_toolingbom.

        ls_parent-headerid           = lv_uuid.
        ls_parent-bomno              = lv_bomno.
        ls_parent-product            = ls_req-product1.
        ls_parent-productdescription = ls_req-productdes1.
        ls_parent-plant              = ls_req-plant1.

        "Audit
        ls_parent-createdby     = sy-uname.
        ls_parent-lastchangedby = sy-uname.
        GET TIME STAMP FIELD ls_parent-createdat.
        GET TIME STAMP FIELD ls_parent-lastchangedat.

        MODIFY zdt_toolingbom FROM @ls_parent.

        IF sy-subrc <> 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'Failed to save Tooling BOM header' ).
          RETURN.
        ENDIF.

        "---------------------------------------
        " Save Child Data (Components)
        "---------------------------------------
        DATA: ls_child TYPE zdt_toolbomcomp.

        LOOP AT ls_req-to_toolingbomcomponent INTO DATA(ls_req_comp).

          CLEAR ls_child.

          "Link with parent
          ls_child-headerid = lv_uuid.

          "Generate child UUID
          ls_child-childid = cl_system_uuid=>create_uuid_x16_static( ).

          ls_child-bomno               = ls_req_comp-bomno1.
          ls_child-product             = ls_req_comp-product1.
          ls_child-plant               = ls_req_comp-plant1.
          ls_child-baseqty             = ls_req_comp-baseqty1.
          ls_child-component           = ls_req_comp-component1.
          ls_child-componentdesc       = ls_req_comp-componentdesc1.
          ls_child-units               = ls_req_comp-units1.
          ls_child-noofinserts         = ls_req_comp-numberofinsert1.
          ls_child-toollifecuttingedge = ls_req_comp-toollifecuttingedge1.
          ls_child-noofcuttingedge     = ls_req_comp-noofcuttingedge1.

          ls_child-createdby     = sy-uname.
          ls_child-lastchangedby = sy-uname.
          GET TIME STAMP FIELD ls_child-createdat.
          GET TIME STAMP FIELD ls_child-lastchangedat.

          MODIFY zdt_toolbomcomp FROM @ls_child.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text(
              |Failed to save component { ls_req_comp-component1 }| ).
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
        response->set_text( |Tooling BOM { ls_req-product1 } created Successfully.| ).
      CATCH cx_root INTO DATA(lx_error).

        "---------------------------------------
        " SERVER ERROR
        "---------------------------------------
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
