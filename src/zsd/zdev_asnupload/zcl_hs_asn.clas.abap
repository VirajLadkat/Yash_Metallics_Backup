CLASS ZCL_HS_ASN DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_asn,
             invoicenumber TYPE string,
             invoicedate   TYPE string,
             amount     TYPE string,
             asnno       TYPE string,
           END OF ty_asn.

    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_ASN IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_error_msg      TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    TRY.
        DATA(lv_body) = request->get_text( ).
        DATA(lt_req) = request->get_form_fields( ).
        DATA(lv_type) = VALUE #( lt_req[ name = 'type' ]-value OPTIONAL ).


*===================================================
*                TABLE: ZDT_ASN
*===================================================
        IF lv_type = 'ASN'.
          DATA: ls_asn TYPE ty_asn.
          DATA: ls_asn1 TYPE zdt_asn.

          CLEAR: ls_asn, ls_asn1.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_asn ) ).

          ls_asn1-client                  = sy-mandt.
          ls_asn1-invoicenumber           = ls_asn-invoicenumber.
          ls_asn1-invoicedate             = ls_asn-invoicedate.
          ls_asn1-amount               = ls_asn-amount.
          ls_asn1-asnno                 = ls_asn-asnno.
          ls_asn1-createdby               = sy-uname.
          GET TIME STAMP FIELD ls_asn1-createdat.

          "-------------------------------
          " Save ASN
          "-------------------------------
          MODIFY zdt_asn FROM @ls_asn1.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to ASN Table' ).
            RETURN.
          ENDIF.


            COMMIT WORK.
            response->set_status( i_code = 201 ).
            response->set_text( 'Lot Posted Successfully' ).
          ENDIF.

        CATCH cx_root INTO DATA(lx_error).
          response->set_status( i_code = 500 ).
          response->set_text( lx_error->get_text( ) ).
      ENDTRY.
    ENDMETHOD.
ENDCLASS.
