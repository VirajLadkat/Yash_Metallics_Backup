CLASS zcl_pdf_generate DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_xml,
             lv_xml TYPE string,
           END OF ty_xml.

    TYPES tt_xml TYPE TABLE OF ty_xml WITH NON-UNIQUE KEY lv_xml.

    TYPES: BEGIN OF ty_head,
             form_template TYPE string,
             tt_xml        TYPE tt_xml,
           END OF ty_head.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PDF_GENERATE IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: ls_head TYPE ty_head.
    DATA(lo_merger) = cl_rspo_pdf_merger=>create_instance( ).
    DATA(lv_payload) = request->get_text( ).
    DATA: lv_merged_error TYPE string.
    TRY.
        xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_head ) ).

        LOOP AT ls_head-tt_xml INTO DATA(ls_xml).
          CALL METHOD zcl_adobe_generate=>generate_pdf
            EXPORTING
              iv_form_name  = ls_head-form_template
              iv_xml        = ls_xml-lv_xml
            IMPORTING
              ev_status     = DATA(lv_status)
              ev_pdf_base64 = DATA(lv_pdf_base64)
              ev_pdf_error  = DATA(lv_pdf_error).
          IF lv_status NE 'E'.
            DATA(lv_pdf_xstring) = xco_cp=>string( lv_pdf_base64 )->as_xstring( xco_cp_binary=>text_encoding->base64 )->value.
            lo_merger->add_document( lv_pdf_xstring ).
          ELSE.
            EXIT.
          ENDIF.
        ENDLOOP.

        DATA(lv_pdf_merged) = lo_merger->merge_documents( ).
        IF lv_status NE 'E'.
          DATA(lv_pdf_merged_base64) = xco_cp=>xstring( lv_pdf_merged )->as_string( xco_cp_binary=>text_encoding->base64 )->value.
          response->set_status( 201 ).
          response->set_text( lv_pdf_merged_base64 ).
        ELSE.
          response->set_status( 400 ).
          response->set_text( lv_pdf_error ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_root).
        response->set_status( 500 ).
        response->set_text( lx_root->get_longtext(  ) ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
