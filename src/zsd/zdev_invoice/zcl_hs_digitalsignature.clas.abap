CLASS zcl_hs_digitalsignature DEFINITION
  PUBLIC
  INHERITING FROM zcl_adobe_generate
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

  PRIVATE SECTION.
    CONSTANTS:
      c_sign_url     TYPE string VALUE `https://ympl.co.in:4000/api/SignPdf`,
      c_max_attempts TYPE i      VALUE 1.

    METHODS:
      send_error
        IMPORTING io_response TYPE REF TO if_web_http_response
                  iv_text     TYPE string,

      sign_pdf
        IMPORTING iv_pdf_base64        TYPE string
                  iv_company_code      TYPE string
        EXPORTING ev_signed_pdf_base64 TYPE string
                  ev_error             TYPE string,

      call_sign_api
        IMPORTING iv_pdf_xstring   TYPE xstring
                  iv_company_code  TYPE string
        EXPORTING ev_signed_xstr TYPE xstring
                  ev_http_code   TYPE i
                  ev_error       TYPE string,

      is_retryable
        IMPORTING iv_http_code    TYPE i
                  iv_error        TYPE string
        RETURNING VALUE(rv_retry) TYPE abap_bool.
ENDCLASS.



CLASS ZCL_HS_DIGITALSIGNATURE IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    TYPES: BEGIN OF ty_xml_item,
             lv_xml TYPE string,
           END OF ty_xml_item,
           BEGIN OF ty_ds_request,
             company_code  TYPE string,
             form_template TYPE string,
             pdf_base64    TYPE string,
             tt_xml        TYPE STANDARD TABLE OF ty_xml_item WITH EMPTY KEY,
           END OF ty_ds_request.

    DATA: ls_request    TYPE ty_ds_request,
          lt_signed     TYPE string_table,
          lv_status     TYPE c LENGTH 1,
          lv_pdf_base64 TYPE string,
          lv_signed     TYPE string,
          lv_pdf_error  TYPE string,
          lv_error      TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    TRY.
        xco_cp_json=>data->from_string( request->get_text( ) )->write_to( REF #( ls_request ) ).
      CATCH cx_root INTO DATA(lx_json).
        send_error( io_response = response iv_text = lx_json->get_text( ) ).
        RETURN.
    ENDTRY.

    IF ls_request-company_code IS INITIAL.
      send_error( io_response = response iv_text = `company_code missing in request body` ).
      RETURN.
    ENDIF.

    " Pre-merged PDF supplied: skip generation, just sign it once
    IF ls_request-pdf_base64 IS NOT INITIAL.
      CONDENSE ls_request-company_code.
      sign_pdf( EXPORTING iv_pdf_base64        = ls_request-pdf_base64
                          iv_company_code      = ls_request-company_code
                IMPORTING ev_signed_pdf_base64 = lv_signed
                          ev_error             = lv_error ).
      IF lv_error IS NOT INITIAL.
        send_error( io_response = response
                    iv_text = |Company Code sent: '{ ls_request-company_code }' - { lv_error }| ).
        RETURN.
      ENDIF.

      REPLACE ALL OCCURRENCES OF REGEX '\s' IN lv_signed WITH ''.
      response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      response->set_status( i_code = 200 ).
      response->set_text( |["{ lv_signed }"]| ).
      RETURN.
    ENDIF.

    IF ls_request-form_template IS INITIAL OR ls_request-tt_xml IS INITIAL.
      send_error( io_response = response iv_text = `form_template / tt_xml missing in request body` ).
      RETURN.
    ENDIF.

    " For every invoice XML: generate PDF (Adobe) -> sign it (SignPdf API)
    LOOP AT ls_request-tt_xml INTO DATA(ls_xml).
      DATA(lv_no) = sy-tabix.
      CLEAR: lv_status, lv_pdf_base64, lv_pdf_error, lv_signed, lv_error.

      TRY.
          generate_pdf(
            EXPORTING iv_form_name  = ls_request-form_template
                      iv_xml        = ls_xml-lv_xml
            IMPORTING ev_status     = lv_status
                      ev_pdf_base64 = lv_pdf_base64
                      ev_pdf_error  = lv_pdf_error ).
        CATCH cx_root INTO DATA(lx_gen).
          send_error( io_response = response iv_text = |Invoice { lv_no }: { lx_gen->get_text( ) }| ).
          RETURN.
      ENDTRY.

      IF lv_status <> 'S' OR lv_pdf_base64 IS INITIAL.
        send_error( io_response = response
                    iv_text     = |Invoice { lv_no }: | &&
                                  COND string( WHEN lv_pdf_error IS NOT INITIAL
                                               THEN lv_pdf_error
                                               ELSE `generate_pdf returned no PDF` ) ).
        RETURN.
      ENDIF.

      CONDENSE ls_request-company_code.

      sign_pdf( EXPORTING iv_pdf_base64        = lv_pdf_base64
                          iv_company_code      = ls_request-company_code
                IMPORTING ev_signed_pdf_base64 = lv_signed
                          ev_error             = lv_error ).
      IF lv_error IS NOT INITIAL.
        send_error( io_response = response
                    iv_text = |Invoice { lv_no } (Company Code sent: '{ ls_request-company_code }'): { lv_error }| ).
        RETURN.
      ENDIF.

      REPLACE ALL OCCURRENCES OF REGEX '\s' IN lv_signed WITH ''.
      APPEND lv_signed TO lt_signed.
    ENDLOOP.

    " Return all signed PDFs as JSON array of Base64 strings (same order as tt_xml)
    response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
    response->set_status( i_code = 200 ).
    response->set_text( |["{ concat_lines_of( table = lt_signed sep = `","` ) }"]| ).
  ENDMETHOD.


  METHOD send_error.
    io_response->set_status( i_code = 500 ).
    io_response->set_text( iv_text ).
  ENDMETHOD.


  METHOD sign_pdf.
    DATA: lv_b64    TYPE string,
          lv_pdf    TYPE xstring,
          lv_signed TYPE xstring,
          lv_code   TYPE i,
          lv_attempt TYPE i.

    CLEAR: ev_signed_pdf_base64, ev_error.

    lv_b64 = iv_pdf_base64.
    REPLACE ALL OCCURRENCES OF REGEX '\s' IN lv_b64 WITH ''.

    TRY.
        lv_pdf = cl_web_http_utility=>decode_x_base64( lv_b64 ).
      CATCH cx_root INTO DATA(lx_decode).
        ev_error = lx_decode->get_text( ).
        RETURN.
    ENDTRY.

    " Check the PDF before sending: size, starts with %PDF-, ends with %%EOF
    DATA(lv_len) = xstrlen( lv_pdf ).
    IF lv_len < 16.
      ev_error = |Generated PDF is too small ({ lv_len } bytes)|.
      RETURN.
    ENDIF.

    IF lv_pdf(5) <> CONV xstring( '255044462D' ).
      ev_error = 'Generated file does not start with %PDF-'.
      RETURN.
    ENDIF.

        DATA(lv_tail_off) = nmax( val1 = lv_len - 1024 val2 = 0 ).
    DATA(lv_tail)     = lv_pdf+lv_tail_off.
    DATA(lv_tail_hex) = |{ lv_tail }|.
    IF lv_tail_hex NS '2525454F46'.
      ev_error = |Generated PDF has no %%EOF marker in last 1024 bytes (size { lv_len } bytes), file is truncated|.
      RETURN.
    ENDIF.

    " Call SignPdf API, retry only for retryable errors
    DO c_max_attempts TIMES.
      lv_attempt = sy-index.
      call_sign_api( EXPORTING iv_pdf_xstring  = lv_pdf
                               iv_company_code = iv_company_code
                     IMPORTING ev_signed_xstr  = lv_signed
                               ev_http_code   = lv_code
                               ev_error       = ev_error ).
      IF ev_error IS INITIAL OR is_retryable( iv_http_code = lv_code iv_error = ev_error ) = abap_false.
        EXIT.
      ENDIF.
    ENDDO.

    IF ev_error IS NOT INITIAL.
      ev_error = |{ ev_error } (SignPdf attempts: { lv_attempt })|.
      RETURN.
    ENDIF.

    ev_signed_pdf_base64 = cl_web_http_utility=>encode_x_base64( lv_signed ).
  ENDMETHOD.


  METHOD call_sign_api.
    DATA lo_client TYPE REF TO if_web_http_client.

    CLEAR: ev_signed_xstr, ev_http_code, ev_error.

    TRY.
        lo_client = cl_web_http_client_manager=>create_by_http_destination(
                      cl_http_destination_provider=>create_by_url( c_sign_url ) ).
        DATA(lo_request) = lo_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'documentType' i_value = 'Invoice' ).
        lo_request->set_header_field( i_name = 'sapuserid'    i_value = 'PRIMUS' ).
        lo_request->set_header_field( i_name = 'companycode'  i_value = iv_company_code ).

        " Content-Type is required, without it the API finds no file ("Index was out of range")
        lo_request->set_header_field( i_name = 'Content-Type' i_value = 'multipart/form-data' ).

        " PDF is sent as an uploaded file in a multipart form
        DATA(lo_part) = lo_request->add_multipart( ).
        lo_part->set_header_field( i_name  = 'Content-Disposition'
                                   i_value = 'form-data; name="file"; filename="invoice.pdf"' ).
        lo_part->set_content_type( 'application/pdf' ).
        lo_part->set_binary( iv_pdf_xstring ).

        DATA(lo_response) = lo_client->execute( if_web_http_client=>post ).
        DATA(ls_status)   = lo_response->get_status( ).
        ev_http_code      = ls_status-code.

        IF ls_status-code <> 200.
          ev_error = lo_response->get_text( ).
          IF ev_error IS INITIAL.
            ev_error = |SignPdf failed: HTTP { ls_status-code } { ls_status-reason }|.
          ENDIF.
          lo_client->close( ).
          RETURN.
        ENDIF.

        ev_signed_xstr = lo_response->get_binary( ).
        lo_client->close( ).

        IF ev_signed_xstr IS INITIAL.
          ev_error = 'SignPdf returned an empty response'.
          RETURN.
        ENDIF.

        " API may return 200 with an error text instead of a PDF
        IF xstrlen( ev_signed_xstr ) < 5 OR ev_signed_xstr(5) <> CONV xstring( '255044462D' ).
          ev_error = xco_cp=>xstring( ev_signed_xstr )->as_string( xco_cp_character=>code_page->utf_8 )->value.
          CLEAR ev_signed_xstr.
        ENDIF.

      CATCH cx_root INTO DATA(lx_root).
        ev_error = lx_root->get_text( ).
        IF lo_client IS BOUND.
          TRY.
              lo_client->close( ).
            CATCH cx_root.
          ENDTRY.
        ENDIF.
    ENDTRY.
  ENDMETHOD.


  METHOD is_retryable.
    rv_retry = xsdbool( iv_http_code = 501
                        OR iv_error CS 'Index was out of range'
                        OR iv_error CS 'xref subsection'
                        OR iv_error CS 'trailer not found' ).
  ENDMETHOD.
ENDCLASS.
