CLASS zcl_hs_grr_lrno DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_grr,
             invoicenumber TYPE string,
             invoicedate   TYPE string,
             grrnumber     TYPE string,
             grrdate       TYPE string,
             grrqty        TYPE string,
           END OF ty_grr.

    TYPES: BEGIN OF ty_lrno,
             invoicenumber TYPE string,
             invoicedate   TYPE string,
             lrnumber      TYPE string,
             lrdate        TYPE string,
           END OF ty_lrno.

    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_GRR_LRNO IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_error_msg      TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    TRY.
        DATA(lv_body) = request->get_text( ).
        DATA(lt_req) = request->get_form_fields( ).
        DATA(lv_type) = VALUE #( lt_req[ name = 'type' ]-value OPTIONAL ).


*===================================================
*                TABLE: ZDT_GRR
*===================================================
        IF lv_type = 'GRR'.
          DATA: ls_grr TYPE ty_grr.
          DATA: ls_grr1 TYPE zdt_grr.

          CLEAR: ls_grr, ls_grr1.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_grr ) ).

          ls_grr1-client                  = sy-mandt.
          ls_grr1-invoicenumber           = ls_grr-invoicenumber.
          ls_grr1-invoicedate             = ls_grr-invoicedate.
          ls_grr1-grrnumber               = ls_grr-grrnumber.
          ls_grr1-grrdate                 = ls_grr-grrdate.
          ls_grr1-grrqty                  = ls_grr-grrqty.
          ls_grr1-createdby               = sy-uname.
          GET TIME STAMP FIELD ls_grr1-createdat.

          "-------------------------------
          " Save GRR
          "-------------------------------
          MODIFY zdt_grr FROM @ls_grr1.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to GRR Table' ).
            RETURN.
          ENDIF.




*===================================================
*                TABLE: ZDT_LR
*===================================================
          ELSEIF lv_type = 'LR'.
            DATA: ls_lr TYPE ty_lrno.
            DATA: ls_lr1 TYPE zdt_lrno.

            CLEAR: ls_lr, ls_lr1.
            xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_lr ) ).

            ls_lr1-client                  = sy-mandt.
            ls_lr1-invoicenumber           = ls_lr-invoicenumber.
            ls_lr1-invoicedate             = ls_lr-invoicedate.
            ls_lr1-lrnumber                = ls_lr-lrnumber.
            ls_lr1-lrdate                  = ls_lr-lrdate.
            ls_lr1-createdby               = sy-uname.
            GET TIME STAMP FIELD ls_lr1-createdat.

            "-------------------------------
            " Save LR Number
            "-------------------------------
            MODIFY zdt_lrno FROM @ls_lr1.
            IF sy-subrc <> 0.
              response->set_status( i_code = 400 ).
              response->set_text( 'Failed to save to LR Table' ).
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
