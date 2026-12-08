CLASS zcl_hs_supplier_dts_save DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    "---------------------------------------
    " Row Structure (Component)
    "---------------------------------------
    TYPES: BEGIN OF ty_supplier_row,
             prdorder1          TYPE string,
             material1          TYPE string,
             supplier1          TYPE string,
             operation1         TYPE string,
             operationtext1     TYPE string,
             plant1             TYPE string,
             quantity1          TYPE string,
             postingdate1       TYPE string,
             confirmationgroup1 TYPE string,
             confirmationno1    TYPE string,
           END OF ty_supplier_row.

    TYPES tt_supplier_row TYPE STANDARD TABLE OF ty_supplier_row WITH EMPTY KEY.

    "---------------------------------------
    " Request Payload
    " NOTE: field name must match the JSON key sent by the
    " UI5 app -> { to_supplier: [ {...}, {...} ] }
    "---------------------------------------
    TYPES: BEGIN OF ty_supplier_request,
             to_supplier TYPE tt_supplier_row,
           END OF ty_supplier_request.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_SUPPLIER_DTS_SAVE IMPLEMENTATION.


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

        DATA: ls_req TYPE ty_supplier_request.

        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

        "---------------------------------------
        " Basic validation
        "---------------------------------------
        IF lines( ls_req-to_supplier ) = 0.
          response->set_status( i_code = 400 ).
          response->set_text( 'At least one Supplier Details row is required' ).
          RETURN.
        ENDIF.

        "---------------------------------------
        " Save Rows
        "---------------------------------------
        DATA: ls_supplier TYPE zdt_supplier_dts.
        DATA: lv_srno     TYPE i VALUE 0.

        LOOP AT ls_req-to_supplier INTO DATA(ls_req_row).

          CLEAR ls_supplier.

          "Generate unique UUID per row (only key besides client)
          ls_supplier-uiid = cl_system_uuid=>create_uuid_x16_static( ).

          ls_supplier-prdorder          = ls_req_row-prdorder1.
          ls_supplier-material          = ls_req_row-material1.
          ls_supplier-supplier          = ls_req_row-supplier1.
          ls_supplier-operation         = ls_req_row-operation1.
          ls_supplier-operationtext     = ls_req_row-operationtext1.
          ls_supplier-plant             = ls_req_row-plant1.
          ls_supplier-quantity          = ls_req_row-quantity1.
          ls_supplier-postingdate       = ls_req_row-postingdate1.
          ls_supplier-confirmationgroup = ls_req_row-confirmationgroup1.
          ls_supplier-confirmationno    = ls_req_row-confirmationno1.

          ls_supplier-createdby     = sy-uname.
          ls_supplier-lastchangedby = sy-uname.
          GET TIME STAMP FIELD ls_supplier-createdat.
          GET TIME STAMP FIELD ls_supplier-lastchangedat.

          MODIFY zdt_supplier_dts FROM @ls_supplier.

          lv_srno = lv_srno + 1.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text(
              |Failed to save Supplier Details row { lv_srno }| ).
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
        response->set_text( |Supplier Details data created Successfully.| ).

      CATCH cx_root INTO DATA(lx_error).

        "---------------------------------------
        " SERVER ERROR
        "---------------------------------------
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
