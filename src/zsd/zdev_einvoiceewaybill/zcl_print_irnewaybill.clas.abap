CLASS zcl_print_irnewaybill DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_payload,
             irn             TYPE string,
             ewbno           TYPE string,
             billingdocument TYPE string,
             plantgstin      TYPE string,
             print_type      TYPE string, " 'DETAILED' or 'SUMMARY'
           END OF ty_payload.

    INTERFACES: if_http_service_extension,
      if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.

    DATA: ls_gspdata     TYPE zdt_gspprtnr_crd,
          lv_x_con_token TYPE string.

    METHODS: print_irnewaybill
      IMPORTING
        is_header  TYPE zstr_authheader
        is_payload TYPE ty_payload
      EXPORTING
        ev_success TYPE string
        ev_error   TYPE string.

ENDCLASS.



CLASS zcl_print_irnewaybill IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: ls_payload  TYPE ty_payload,
          lv_gstin    TYPE stcd3,
          lv_url      TYPE string,
          lv_auth_url TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin'      i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(lv_payload) = request->get_text( ).
    DATA(lo_einv_authenticate) = NEW zcl_einv_authenticate( ).

    " 1. Parse JSON payload if request body is provided
    IF lv_payload IS NOT INITIAL.
      TRY.
          xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
        CATCH cx_root INTO DATA(lx_json_err).
          DATA(lv_pld_error) = lx_json_err->get_text( ).
          response->set_status( i_code = 400 ).
          response->set_text( |INVALID_PAYLOAD: { lv_pld_error }| ).
          RETURN.
      ENDTRY.
    ENDIF.

    " 2. Read / fallback to URL query parameters
    IF ls_payload-irn IS INITIAL.
      ls_payload-irn = request->get_form_field( 'irn' ).
    ENDIF.

    IF ls_payload-ewbno IS INITIAL.
      ls_payload-ewbno = request->get_form_field( 'ewbNo' ).
      IF ls_payload-ewbno IS INITIAL.
        ls_payload-ewbno = request->get_form_field( 'ewbno' ).
      ENDIF.
    ENDIF.

    IF ls_payload-plantgstin IS INITIAL.
      ls_payload-plantgstin = request->get_form_field( 'plantgstin' ).
      IF ls_payload-plantgstin IS INITIAL.
        ls_payload-plantgstin = request->get_form_field( 'gstin' ).
      ENDIF.
    ENDIF.

    IF ls_payload-billingdocument IS INITIAL.
      ls_payload-billingdocument = request->get_form_field( 'billingdocument' ).
    ENDIF.

    IF ls_payload-print_type IS INITIAL.
      ls_payload-print_type = request->get_form_field( 'print_type' ).
      IF ls_payload-print_type IS INITIAL.
        ls_payload-print_type = request->get_form_field( 'generatePdf' ).
      ENDIF.
      IF ls_payload-print_type IS INITIAL.
        ls_payload-print_type = request->get_form_field( 'generatepdf' ).
      ENDIF.
    ENDIF.

    IF ls_payload-print_type IS INITIAL.
      ls_payload-print_type = 'DETAILED'.
    ENDIF.

    IF ls_payload-irn IS INITIAL.
      response->set_status( i_code = 400 ).
      response->set_text( 'INVALID_REQUEST: irn (IRN Number) is mandatory.' ).
      RETURN.
    ENDIF.

    IF ls_payload-ewbno IS INITIAL.
      response->set_status( i_code = 400 ).
      response->set_text( 'INVALID_REQUEST: ewbNo (E-Way Bill Number) is mandatory.' ).
      RETURN.
    ENDIF.

    " 3. Determine endpoint URLs & GSTIN based on system ID
    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
      lv_gstin    = '27AAGCR7050Q1ZQ'.
      lv_url      = 'https://qa.gsthero.com/einvoice/v1.03/invoice/generate_eway_bill_print_pdf'.
      lv_auth_url = 'https://qa.gsthero.com/einvoice/v1.03/authentication'.
    ELSE.
      lv_gstin    = ls_payload-plantgstin.
      lv_url      = 'https://api.gsthero.com/einvoice/v1.03/invoice/generate_eway_bill_print_pdf'.
      lv_auth_url = 'https://api.gsthero.com/einvoice/v1.03/authentication'.
    ENDIF.

    DATA(lv_global_now) = utclong_current( ).

    CONVERT UTCLONG lv_global_now
            TIME ZONE 'INDIA'
            INTO DATE DATA(lv_date)
                 TIME DATA(lv_time).
    DATA(lv_timestamp_str) = |{ lv_date DATE = RAW }{ lv_time TIME = RAW }|.

    " 4. Fetch GSP Partner credentials
    SELECT SINGLE
        FROM zdt_gspprtnr_crd
        FIELDS gstin,
               client_id,
               client_secret,
               username,
               password,
               einv_userid,
               einv_password
        WHERE gstin = @lv_gstin
        INTO CORRESPONDING FIELDS OF @ls_gspdata.

    IF ls_gspdata-gstin IS INITIAL OR ls_gspdata-client_id IS INITIAL.
      response->set_status( i_code = 500 ).
      response->set_text( |AUTH_FAILED: No GSP credentials for GSTIN { lv_gstin }| ).
      RETURN.
    ENDIF.

    lv_x_con_token = |{ condense( ls_gspdata-client_id ) }:{ lv_timestamp_str }:{ condense( ls_gspdata-gstin ) }|.

    " 5. Generate Bearer Token
    lo_einv_authenticate->generate_token(
        EXPORTING
            is_gspdata     = ls_gspdata
            iv_x_con_token = lv_x_con_token
            iv_url         = lv_auth_url
        IMPORTING
            es_success = DATA(ls_success_token)
            es_error   = DATA(ls_error_token) ).

    IF ls_success_token-access_token IS INITIAL.
      response->set_status( i_code = 500 ).
      response->set_text( |AUTH_FAILED: { ls_error_token-error } { ls_error_token-message }| ).
      RETURN.
    ENDIF.

    " 6. Prepare Header for Print Call
    DATA(ls_header) = VALUE zstr_authheader(
                                        url               = lv_url
                                        gstin             = ls_gspdata-gstin
                                        action            = 'GENEWBPRINTPDF'
                                        x_connector_token = lv_x_con_token
                                        bearer_token      = ls_success_token-access_token ).

    " 7. Call Print API
    print_irnewaybill(
        EXPORTING
            is_header  = ls_header
            is_payload = ls_payload
        IMPORTING
            ev_success = DATA(lv_success)
            ev_error   = DATA(lv_error) ).

    IF lv_success IS INITIAL.
      response->set_status( i_code = 500 ).
      response->set_text( lv_error ).
    ELSE.
      response->set_status( i_code = 200 ).
      response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      response->set_text( lv_success ).
    ENDIF.

  ENDMETHOD.


  METHOD print_irnewaybill.

    TYPES:
      BEGIN OF ty_api_response,
        status TYPE string,
      END OF ty_api_response.

    DATA: ls_irn_ewaybill TYPE zdt_irn_ewaybill,
          ls_api_response TYPE ty_api_response.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    TRY.
        " Construct URL with query parameters ?irn=...&ewbNo=...
        DATA(lv_target_url) = |{ is_header-url }?irn={ is_payload-irn }&ewbNo={ is_payload-ewbno }|.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( lv_target_url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'Content-Type'           i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Accept'                 i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'action'                 i_value = is_header-action ).
        lo_request->set_header_field( i_name = 'gstin'                  i_value = is_header-gstin ).
        lo_request->set_header_field( i_name = 'X-Connector-Auth-Token' i_value = condense( is_header-x_connector_token ) ).
        lo_request->set_header_field( i_name = 'X-Connector-Version'    i_value = '1.2' ).
        lo_request->set_header_field( i_name = 'X-Product-Version'      i_value = '1.2' ).
        lo_request->set_header_field( i_name = 'print_type'             i_value = COND string( WHEN is_payload-print_type IS NOT INITIAL
                                                                                               THEN is_payload-print_type
                                                                                               ELSE 'DETAILED' ) ).
        lo_request->set_authorization_bearer( is_header-bearer_token ).

        " Execute GET request
        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>get ).
        DATA(ls_status)   = lo_response->get_status( ).
        DATA(lv_text)     = lo_response->get_text( ).
        lo_http_client->close( ).

        " Replace DEV download host with QA host for QA systems
        IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
          lv_text = replace( val  = lv_text
                             sub  = 'dev.gsthero.com'
                             with = 'qa.gsthero.com'
                             occ  = 0 ).
        ENDIF.

        " Extract download link
        DATA: lv_download_link TYPE string.
        FIND FIRST OCCURRENCE OF REGEX '"downloadEwbPrintLink"\s*:\s*"([^"]+)"'
          IN lv_text
          SUBMATCHES lv_download_link.

        IF lv_download_link IS INITIAL.
          FIND FIRST OCCURRENCE OF REGEX '"downloadLink"\s*:\s*"([^"]+)"'
            IN lv_text
            SUBMATCHES lv_download_link.
        ENDIF.

        " Fetch PDF binary with 404 retry handling
        IF lv_download_link IS NOT INITIAL.
          TRY.
              DATA(lo_pdf_dest)   = cl_http_destination_provider=>create_by_url( lv_download_link ).
              DATA(lo_pdf_client) = cl_web_http_client_manager=>create_by_http_destination( lo_pdf_dest ).
              DATA: lv_pdf_bin TYPE xstring.

              DO 3 TIMES.
                DATA(lo_pdf_resp) = lo_pdf_client->execute( if_web_http_client=>get ).
                IF lo_pdf_resp->get_status( )-code = 200.
                  lv_pdf_bin = lo_pdf_resp->get_binary( ).
                  EXIT.
                ELSEIF lo_pdf_resp->get_status( )-code = 404.
                  WAIT UP TO 1 SECONDS.
                ELSE.
                  EXIT.
                ENDIF.
              ENDDO.

              lo_pdf_client->close( ).

              IF lv_pdf_bin IS NOT INITIAL.
                DATA(lv_pdf_b64) = cl_web_http_utility=>encode_x_base64( lv_pdf_bin ).
                IF lv_text CS '"data":{'.
                  lv_text = replace( val  = lv_text
                                     sub  = '"data":{'
                                     with = |"data":\{"pdfBase64":"{ lv_pdf_b64 }",|
                                     occ  = 1 ).
                ELSEIF lv_text CS '"data": {'.
                  lv_text = replace( val  = lv_text
                                     sub  = '"data": {'
                                     with = |"data": \{"pdfBase64":"{ lv_pdf_b64 }",|
                                     occ  = 1 ).
                ENDIF.
              ENDIF.
            CATCH cx_root.
          ENDTRY.
        ENDIF.

        TRY.
            xco_cp_json=>data->from_string( lv_text )->write_to( REF #( ls_api_response ) ).
          CATCH cx_root INTO DATA(lx_json_parse_err).
            DATA(lv_parse_error) = lx_json_parse_err->get_text( ).
            ev_error = |PARSE_ERROR: { lv_parse_error } BODY={ lv_text }|.
            RETURN.
        ENDTRY.

        DATA(lv_status_char) = COND char1( WHEN ls_api_response-status = '1'
                                             OR lv_text CS '"status":"1"'
                                             OR lv_text CS '"status":1'
                                           THEN 'S'
                                           ELSE 'E' ).

        DATA(lv_invoice) = COND string( WHEN is_payload-billingdocument IS NOT INITIAL
                                        THEN |{ is_payload-billingdocument ALPHA = IN }| ).

        CLEAR ls_irn_ewaybill.
        ls_irn_ewaybill = VALUE #(
              client                  = sy-mandt
              actionname              = 'GENEWBPRINTPDF'
              invoice                 = lv_invoice
              irn                     = is_payload-irn
              status                  = lv_status_char
              postingdate             = cl_abap_context_info=>get_system_date( )
              postingtime             = cl_abap_context_info=>get_system_time( )
              ewaybillno              = is_payload-ewbno
              requestjson             = |irn={ is_payload-irn }&ewbNo={ is_payload-ewbno }&print_type={ is_payload-print_type }|
              responsejson            = lv_text
              actiondescription       = 'GENEWBPRINTPDF-Generate IRN EWB Print PDF'
              lastchangedat           = lv_timestamp
              lastchangedby           = lv_user
              locallastchangedat      = lv_timestamp
        ).

        IF lv_status_char = 'S'.
          IF lv_invoice IS NOT INITIAL.
            SELECT SINGLE inv_uuid, createdat, createdby
              FROM zdt_irn_ewaybill
              WHERE actionname = 'GENEWBPRINTPDF'
                AND invoice    = @lv_invoice
              INTO @DATA(ls_existing_ewb).
          ELSE.
            SELECT SINGLE inv_uuid, createdat, createdby
              FROM zdt_irn_ewaybill
              WHERE actionname = 'GENEWBPRINTPDF'
                AND ewaybillno = @is_payload-ewbno
              INTO @ls_existing_ewb.
          ENDIF.

          IF sy-subrc = 0.
            ls_irn_ewaybill-inv_uuid   = ls_existing_ewb-inv_uuid.
            ls_irn_ewaybill-createdat  = ls_existing_ewb-createdat.
            ls_irn_ewaybill-createdby  = ls_existing_ewb-createdby.
          ELSE.
            ls_irn_ewaybill-inv_uuid   = cl_system_uuid=>create_uuid_x16_static( ).
            ls_irn_ewaybill-createdat  = lv_timestamp.
            ls_irn_ewaybill-createdby  = lv_user.
          ENDIF.

          MODIFY zdt_irn_ewaybill FROM @ls_irn_ewaybill.

        ELSE.
          ls_irn_ewaybill-inv_uuid   = cl_system_uuid=>create_uuid_x16_static( ).
          ls_irn_ewaybill-createdat  = lv_timestamp.
          ls_irn_ewaybill-createdby  = lv_user.

          INSERT zdt_irn_ewaybill FROM @ls_irn_ewaybill.
        ENDIF.

        IF lv_status_char = 'S'.
          ev_success = lv_text.
        ELSE.
          ev_error = lv_text.
        ENDIF.

      CATCH cx_web_http_client_error INTO DATA(lx_http).
        ev_error = |HTTP_ERROR: { lx_http->get_text( ) }|.

      CATCH cx_root INTO DATA(lx_root).
        ev_error = |ERROR: { lx_root->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.

