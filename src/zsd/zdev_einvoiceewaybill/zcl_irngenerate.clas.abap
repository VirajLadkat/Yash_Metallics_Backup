CLASS zcl_irngenerate DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES: if_http_service_extension,
      if_oo_adt_classrun.

    TYPES: BEGIN OF ty_payload,
             billingdocument TYPE string,
             plantgstin      TYPE string,
             payload         TYPE string,
           END OF ty_payload.

    METHODS:
      generate_irn
        IMPORTING
          is_header  TYPE zstr_authheader
          is_payload TYPE ty_payload
        EXPORTING
          ev_success TYPE string
          ev_error   TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    DATA: ls_gspdata     TYPE zdt_gspprtnr_crd,
          lv_x_con_token TYPE string.
ENDCLASS.



CLASS ZCL_IRNGENERATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*
*    SELECT SINGLE * FROM zdt_irn_ewaybill
*    WHERE inv_uuid = '42010A0BC8E01FE1ADE9CA73EF1181E0'
*    INTO @DATA(ls_inv).
*
*    ls_inv-ewaybillno = '261010609458'.
*
*    MODIFY zdt_irn_ewaybill FROM @ls_inv.

*    DATA: lv_body TYPE string.
*
*    DATA(lo_einv_authenticate) = NEW zcl_einv_authenticate( ).
*
*    DATA(lv_global_now) = utclong_current( ).
*
*    CONVERT UTCLONG lv_global_now
*            TIME ZONE 'INDIA'
*            INTO DATE DATA(lv_date)
*                 TIME DATA(lv_time).
*    DATA(lv_timestamp_str) = |{ lv_date DATE = RAW }{ lv_time TIME = RAW }|.
*
*    lo_einv_authenticate->generate_token(
*        EXPORTING
*            is_gspdata     = ls_gspdata
*            iv_x_con_token = lv_x_con_token
*        IMPORTING
*            es_success = DATA(ls_success_token)
*            es_error   = DATA(ls_error_token) ).
*
*    IF ls_success_token-access_token IS INITIAL.
*      out->write( |AUTH_FAILED: { ls_error_token-error } { ls_error_token-message }| ).
*      RETURN.
*    ENDIF.
*
*    DATA(ls_header) = VALUE zstr_authheader(
*                                        url               = 'https://qa.gsthero.com/einvoice/v1.03/invoice'
*                                        gstin             = '05AALFP1139Q003'
*                                        action            = 'GENERATEIRN'
*                                        x_connector_token = lv_x_con_token
*                                        bearer_token      = ls_success_token-access_token ).
*
*    lv_body = ''.
*
*    DATA: ls_payload TYPE ty_payload.
*    ls_payload-billingdocument = ''.
*    ls_payload-payload = lv_body.
*    generate_irn(
*        EXPORTING
*            is_header  = ls_header
*            is_payload = ls_payload
*        IMPORTING
*            ev_success = DATA(lv_success)
*            ev_error   = DATA(lv_error) ).
*
*    out->write( lv_success ).
*    out->write( lv_error ).

  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: ls_payload  TYPE ty_payload,
          lv_gstin    TYPE stcd3,
          lv_url      TYPE string,
          lv_auth_url TYPE string.
    DATA(lo_einv_authenticate) = NEW zcl_einv_authenticate( ).

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(lv_payload) = request->get_text( ).

    TRY.
        xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
      CATCH cx_root INTO DATA(lx_json_err).
        DATA(lv_pld_error) = lx_json_err->get_text( ).
        response->set_status( i_code = 400 ).
        response->set_text( |INVALID_PAYLOAD: { lv_pld_error }| ).
        RETURN.
    ENDTRY.

    IF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' ) AND ls_payload-plantgstin <> '27AAGCR7050Q1ZQ'.
      lv_gstin = '27AAGCR7050Q1ZQ'.
    ELSE.
      lv_gstin = ls_payload-plantgstin.
    ENDIF.

*    IF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' ) AND ls_payload-plantgstin <> '27AACCK4472B1ZS'.
*      lv_gstin = '27AACCK4472B1ZS'.
*    ELSE.
*      lv_gstin = ls_payload-plantgstin.
*    ENDIF.

    DATA(lv_global_now) = utclong_current( ).

    CONVERT UTCLONG lv_global_now
            TIME ZONE 'INDIA'
            INTO DATE DATA(lv_date)
                 TIME DATA(lv_time).
    DATA(lv_timestamp_str) = |{ lv_date DATE = RAW }{ lv_time TIME = RAW }|.

    SELECT SINGLE
        FROM zdt_gspprtnr_crd
        FIELDS gstin,
               client_id,
               client_secret ,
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

    IF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' ) AND ls_payload-plantgstin <> '27AAGCR7050Q1ZQ'.
      DATA(lv_with) = '${1}' && lv_gstin.

      REPLACE ALL OCCURRENCES OF PCRE '("sellerDtls"\s*:\s*\{\s*"gstin"\s*:\s*")[^"]+'
        IN ls_payload-payload
        WITH lv_with.
    ENDIF.

    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
      lv_url      = 'https://qa.gsthero.com/einvoice/v1.03/invoice'.
      lv_auth_url = 'https://qa.gsthero.com/einvoice/v1.03/authentication'.
    ENDIF.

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



    DATA(ls_header) = VALUE zstr_authheader(
                                        url               = lv_url
                                        gstin             = ls_gspdata-gstin
                                        action            = 'GENERATEIRN'
                                        x_connector_token = lv_x_con_token
                                        bearer_token      = ls_success_token-access_token ).

    generate_irn(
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
      response->set_status( i_code = 201 ).
      response->set_text( lv_success ).
    ENDIF.
  ENDMETHOD.


  METHOD generate_irn.

    DATA: ls_irn_ewaybill TYPE zdt_irn_ewaybill.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    TYPES:
      BEGIN OF ty_qrcode,
        data TYPE string,
        iss  TYPE string,
      END OF ty_qrcode,

      BEGIN OF ty_data,
        status        TYPE string,
        ewbno         TYPE string,
        qrcode        TYPE ty_qrcode,
        ewbdt         TYPE string,
        irn           TYPE string,
        ewbvalidtill  TYPE string,
        remarks       TYPE string,
        signedqrcode  TYPE string,
        ackno         TYPE string,
        ackdt         TYPE string,
        signedinvoice TYPE string,
      END OF ty_data,

      BEGIN OF ty_error,
        errorcodes TYPE string,
        errormsg   TYPE string,
      END OF ty_error,

      ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,

      BEGIN OF ty_einv_response,
        data   TYPE ty_data,
        info   TYPE string,
        status TYPE string,
        error  TYPE ty_t_error,
      END OF ty_einv_response.

    DATA: lv_json          TYPE string,
          ls_einv_response TYPE ty_einv_response.

    DATA lv_ackdate TYPE d.
    DATA lv_acktime TYPE t.

    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( is_header-url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'Content-Type'           i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Accept'                 i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'action'                 i_value = is_header-action ).
        lo_request->set_header_field( i_name = 'gstin'                  i_value = is_header-gstin ).
        lo_request->set_header_field( i_name = 'X-Connector-Auth-Token' i_value = condense( is_header-x_connector_token ) ).
        lo_request->set_authorization_bearer( is_header-bearer_token ).
        lo_request->set_content_type( 'application/json' ).
        lo_request->set_text( is_payload-payload ).

        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)   = lo_response->get_status( ).
        DATA(lv_text)     = lo_response->get_text( ).
        lo_http_client->close( ).

        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        TRY.
            xco_cp_json=>data->from_string( lv_text )->write_to( REF #( ls_einv_response ) ).
          CATCH cx_root INTO DATA(lx_json_err).
            DATA(lv_error) = lx_json_err->get_text( ).
            ev_error = |PARSE_ERROR: { lv_error } BODY={ lv_text }|.
            RETURN.
        ENDTRY.

        IF ls_einv_response-data-ackdt IS NOT INITIAL.
          SPLIT ls_einv_response-data-ackdt AT space INTO DATA(lv_ack_dt) DATA(lv_ack_tm).
          REPLACE ALL OCCURRENCES OF '-' IN lv_ack_dt WITH ''.
          REPLACE ALL OCCURRENCES OF ':' IN lv_ack_tm WITH ''.
          lv_ackdate = lv_ack_dt.
          lv_acktime = lv_ack_tm.
        ENDIF.

        IF ls_einv_response IS NOT INITIAL.
          CLEAR ls_irn_ewaybill.
          ls_irn_ewaybill = VALUE #(
                  client             = sy-mandt
                  inv_uuid           = lv_uuid
                  actionname         = is_header-action
                  irn                = ls_einv_response-data-irn
                  status             = COND char1( WHEN ls_einv_response-status = '1' THEN 'S' ELSE 'E' )
                  invoice            = |{ is_payload-billingdocument ALPHA = IN }|
                  ackno              = ls_einv_response-data-ackno
                  postingdate        = lv_ackdate
                  postingtime        = lv_acktime
                  signedinvoice      = ls_einv_response-data-signedinvoice
                  signedqrcode       = ls_einv_response-data-signedqrcode
                  ewaybillno         = ls_einv_response-data-ewbno
                  requestjson        = is_payload-payload
                  responsejson       = lv_text
                  actiondescription  = 'Generate IRN'
                  createdat          = lv_timestamp
                  createdby          = lv_user
                  lastchangedat      = lv_timestamp
                  lastchangedby      = lv_user
                  locallastchangedat = lv_timestamp ).
          INSERT zdt_irn_ewaybill FROM @ls_irn_ewaybill.
        ENDIF.

        IF ls_einv_response-status = '1'.
          ev_success = lv_text.
        ELSE.
          ev_error = lv_text.
        ENDIF.

      CATCH cx_web_http_client_error INTO DATA(lx_http).
        ev_error = |HTTP_ERROR: { lx_http->get_text( ) }|.

      CATCH cx_root INTO DATA(lx_root).
        ev_error = |PARSE_ERROR: { lx_root->get_text( ) }|.
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
