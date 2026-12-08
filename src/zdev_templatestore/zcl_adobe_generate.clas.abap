CLASS zcl_adobe_generate DEFINITION
  PUBLIC
*  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES :
      BEGIN OF struct,
        xdp_template TYPE string,
        xml_data     TYPE string,
        form_type    TYPE string,
        form_locale  TYPE string,
        tagged_pdf   TYPE string,
        embed_font   TYPE string,
      END OF struct.

    TYPES lv_char1 TYPE c LENGTH 1.

    CLASS-METHODS :
      generate_pdf
        IMPORTING
                  iv_form_name  TYPE string
                  iv_xml        TYPE string
        EXPORTING ev_status     TYPE lv_char1
                  ev_pdf_base64 TYPE string
                  ev_pdf_error  TYPE string
        RAISING   cx_static_check .
ENDCLASS.



CLASS ZCL_ADOBE_GENERATE IMPLEMENTATION.


  METHOD generate_pdf.
    DATA ev_pdf           TYPE xstring.
    DATA ev_pages         TYPE int4.
    DATA ev_trace_string  TYPE string.
    DATA lv_xml_xstring   TYPE xstring.

    " 1. Fast Structural Input Validation
    IF iv_xml IS INITIAL.
      ev_status = 'E'.
      ev_pdf_error = 'ERROR: XML input data is empty'.
      RETURN.
    ENDIF.

    " 2. Transform the Input String into a UTF-8 XSTRING first.
    " This aligns perfectly with the whitelisted ABAP Cloud capabilities.
    DATA(lv_input_xstring) = xco_cp=>string( iv_xml )->as_xstring(
                               xco_cp_character=>code_page->utf_8
                             )->value.

    " 3. Universal Sanitization via Whitelisted ABAP Cloud iXML Core Factory
    DATA(lo_ixml)           = cl_ixml_core=>create( ).
    DATA(lo_stream_factory) = lo_ixml->create_stream_factory( ).

    " Use the cloud-released binary input stream method
    DATA(lo_istream)        = lo_stream_factory->create_istream_xstring( lv_input_xstring ).
    DATA(lo_document)       = lo_ixml->create_document( ).
    DATA(lo_parser)         = lo_ixml->create_parser(
                                stream_factory = lo_stream_factory
                                istream        = lo_istream
                                document       = lo_document ).

    IF lo_parser->parse( ) <> 0.
      " FALLBACK: If raw payload structure contains broken syntax elements,
      " execute targeted regex repairs directly to safely escape loose tokens.
      DATA(lv_fallback) = iv_xml.
      REPLACE ALL OCCURRENCES OF REGEX ' &(?!amp;|lt;|gt;|quot;|apos;|#)' IN lv_fallback WITH ' &amp;'.
      REPLACE ALL OCCURRENCES OF REGEX '<(?![a-zA-Z_/])' IN lv_fallback WITH '&lt;'.

      " Convert the fixed string stream using correct Cloud XCO parameters
      lv_xml_xstring = xco_cp=>string( lv_fallback )->as_xstring(
                         xco_cp_character=>code_page->utf_8
                       )->value.
    ELSE.
      " SAFE PATH: iXML renderer automatically replaces all illegal text tokens
      " like (&, <, >, ", ') into proper codes during the xstring output export.
      DATA(lo_ostream)  = lo_stream_factory->create_ostream_xstring( lv_xml_xstring ).
      DATA(lo_renderer) = lo_ixml->create_renderer( ostream = lo_ostream document = lo_document ).
      lo_renderer->render( ).
    ENDIF.

    " 4. Fetch Form Template from Cloud Data Store
    SELECT SINGLE FROM zdt_form_temp AS a
    INNER JOIN zdt_xdp_store         AS b
        ON a~templatename = b~templatename
            AND b~isactive = 'X'
    FIELDS
        b~formtemplate
    WHERE a~templatename = @iv_form_name
    INTO @DATA(lv_form_template).

    IF sy-subrc <> 0 OR lv_form_template IS INITIAL.
      ev_status = 'E'.
      ev_pdf_error = 'ERROR: XDP template not found or empty for: ' && iv_form_name.
      RETURN.
    ENDIF.

    " 5. Render PDF via Cloud Adobe Document Services (ADS) Utility
    TRY.
        cl_fp_ads_util=>render_pdf(
          EXPORTING
            iv_xml_data     = lv_xml_xstring
            iv_xdp_layout   = lv_form_template
            iv_locale       = 'en_US'
          IMPORTING
            ev_pdf          = ev_pdf
            ev_pages        = ev_pages
            ev_trace_string = ev_trace_string ).

        ev_status = 'S'.

        " 6. Encode output binary document back to structural base64 string
        ev_pdf_base64 = xco_cp=>xstring( ev_pdf )->as_string(
                          xco_cp_binary=>text_encoding->base64
                        )->value.

      CATCH cx_fp_ads_util INTO DATA(lx_fp_ads_util).
        ev_status = 'E'.
        ev_pdf_error = lx_fp_ads_util->get_text( ) && | Trace: | && ev_trace_string.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
