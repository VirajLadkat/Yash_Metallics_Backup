CLASS zcl_subconewb_generate DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_payload,
             billingdocument TYPE string,
             plantgstin      TYPE string,
             payload         TYPE string,
           END OF ty_payload.

    INTERFACES: if_http_service_extension,
      if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.

    DATA: ls_gspdata     TYPE zdt_gspprtnr_crd,
          lv_x_con_token TYPE string.

    METHODS: generate_subconewb
      IMPORTING
        is_header  TYPE zstr_authheader
        is_payload TYPE ty_payload
      EXPORTING
        ev_success TYPE string
        ev_error   TYPE string.
ENDCLASS.



CLASS ZCL_SUBCONEWB_GENERATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

*    SELECT SINGLE *
*    FROM zdt_irn_ewaybill
*    WHERE inv_uuid = '42010A0BC8E01FE1ADC7FF5DC48D01D0'
*    INTO @DATA(ls_ewb).
*
*    ls_ewb-postingdate = '20260922'.
*    ls_ewb-ewaybillvalidtilldate = '20260923'.
*
*    MODIFY zdt_irn_ewaybill FROM @ls_ewb.


  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: ls_payload  TYPE ty_payload,
          lv_gstin    TYPE stcd3,
          lv_url      TYPE string,
          lv_auth_url TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(lv_payload) = request->get_text( ).

    DATA(lo_einv_authenticate) = NEW zcl_einv_authenticate( ).

    TRY.
        xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
      CATCH cx_root INTO DATA(lx_json_err).
        DATA(lv_pld_error) = lx_json_err->get_text( ).
        response->set_status( i_code = 400 ).
        response->set_text( |INVALID_PAYLOAD: { lv_pld_error }| ).
        RETURN.
    ENDTRY.

    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
      lv_gstin = '27AACCK4472B1ZS'.
      lv_url      = 'https://qa.gsthero.com/ewb/enc/v1.03/ewayapi'.
      lv_auth_url = 'https://qa.gsthero.com/ewb/enc/v1.03/authentication'.

      REPLACE ALL OCCURRENCES OF PCRE '"fromGstin"\s*:\s*"[^"]*"'
        IN ls_payload-payload
        WITH |"fromGstin":"{ lv_gstin }"|.

    ELSE.
      lv_gstin = ls_payload-plantgstin.
    ENDIF.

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
                                        action            = 'GENEWAYBILL'
                                        x_connector_token = lv_x_con_token
                                        bearer_token      = ls_success_token-access_token ).

    generate_subconewb(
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


  METHOD generate_subconewb.

    TYPES:
      BEGIN OF ty_ewb_data,
        ewaybilldate TYPE string,
        ewaybillno   TYPE string,
        validupto    TYPE string,
        alert        TYPE string,
      END OF ty_ewb_data,

      BEGIN OF ty_error,
        errorcodes TYPE string,
        errordesc  TYPE string,
      END OF ty_error,

      ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,

      BEGIN OF ty_ewb_response,
        data   TYPE ty_ewb_data,
        status TYPE string,
        error  TYPE ty_t_error,
      END OF ty_ewb_response,

      BEGIN OF ty_pld_data,
        transporterid   TYPE string,
        transportername TYPE string,
        transmode       TYPE string,
        vehicletype     TYPE string,
        vehicleno       TYPE string,
        transdistance   TYPE string,
        transdocno      TYPE string,
        transdocdate    TYPE string,
      END OF ty_pld_data,

      BEGIN OF ty_ewb_req,
        action TYPE string,
        data   TYPE ty_pld_data,
      END OF ty_ewb_req.

    DATA: ls_irn_ewaybill  TYPE zdt_irn_ewaybill,
          ls_ewb_response  TYPE ty_ewb_response,
          ls_payload       TYPE ty_ewb_req,
          lv_ewbdate       TYPE d,
          lv_validdate     TYPE d,
          lv_transportdate TYPE d,
          lv_ewbtime       TYPE t,
          lv_validtime     TYPE t.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).


    TRY.
        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( is_header-url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        TRY.
            xco_cp_json=>data->from_string( is_payload-payload )->write_to( REF #( ls_payload ) ).
          CATCH cx_root INTO DATA(lx_json_pyld).
            DATA(lv_pyld_error) = lx_json_pyld->get_text( ).
            ev_error = |PARSE_ERROR: { lv_pyld_error }|.
            RETURN.
        ENDTRY.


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
            xco_cp_json=>data->from_string( lv_text )->write_to( REF #( ls_ewb_response ) ).
          CATCH cx_root INTO DATA(lx_json_err).
            DATA(lv_error) = lx_json_err->get_text( ).
            ev_error = |PARSE_ERROR: { lv_error } BODY={ lv_text }|.
            RETURN.
        ENDTRY.

        IF ls_ewb_response-data-ewaybilldate IS NOT INITIAL.

          SPLIT ls_ewb_response-data-ewaybilldate AT space INTO DATA(lv_ewb_dt) DATA(lv_ewb_tm) DATA(lv_ewb_ampm).
          SPLIT lv_ewb_dt AT '/' INTO DATA(lv_edd) DATA(lv_emm) DATA(lv_eyyyy).
          DATA(lv_ewb_date) = |{ lv_eyyyy }{ lv_emm }{ lv_edd }|.
*          REPLACE ALL OCCURRENCES OF '/' IN lv_ewb_dt WITH ''.
*          REPLACE ALL OCCURRENCES OF ':' IN lv_ewb_tm WITH ''.
          SPLIT lv_ewb_tm AT ':' INTO DATA(lv_ehh) DATA(lv_emin) DATA(lv_ess).

          IF lv_ewb_ampm IS NOT INITIAL.
            IF lv_ewb_ampm = 'PM' AND lv_ehh <> '12'.
              lv_ehh = |{ lv_ehh + 12 }|.
            ELSEIF lv_ewb_ampm = 'AM' AND lv_ehh = '12'.
              lv_ehh = '00'.
            ENDIF.
          ENDIF.

          lv_ewb_tm = |{ lv_ehh }{ lv_emin }{ lv_ess }|.

          lv_ewbdate = lv_ewb_date.
          lv_ewbtime = lv_ewb_tm.

        ELSE.
          lv_ewbdate = cl_abap_context_info=>get_system_date( ).
          lv_ewbtime = cl_abap_context_info=>get_system_time( ).
        ENDIF.

        IF ls_ewb_response-data-validupto IS NOT INITIAL.

          SPLIT ls_ewb_response-data-validupto AT space INTO DATA(lv_valid_dt) DATA(lv_valid_tm) DATA(lv_vld_ampm).

          SPLIT lv_valid_dt AT '/' INTO DATA(lv_vdd) DATA(lv_vmm) DATA(lv_vyyyy).
          DATA(lv_valid_date) = |{ lv_vyyyy }{ lv_vmm }{ lv_vdd }|.

*          REPLACE ALL OCCURRENCES OF '/' IN lv_valid_dt WITH ''.
*          REPLACE ALL OCCURRENCES OF ':' IN lv_valid_tm WITH ''.
          SPLIT lv_valid_tm AT ':' INTO DATA(lv_vhh) DATA(lv_vmin) DATA(lv_vss).

          IF lv_vld_ampm IS NOT INITIAL.
            IF lv_vld_ampm = 'PM' AND lv_vhh <> '12'.
              lv_vhh = |{ lv_vhh + 12 }|.
            ELSEIF lv_vld_ampm = 'AM' AND lv_vhh = '12'.
              lv_vhh = '00'.
            ENDIF.
          ENDIF.

          lv_valid_tm = |{ lv_vhh }{ lv_vmin }{ lv_vss }|.

          lv_validdate = lv_valid_date.
          lv_validtime = lv_valid_tm.
        ENDIF.


        IF ls_ewb_response IS NOT INITIAL.
          CLEAR ls_irn_ewaybill.

          IF ls_payload-data-transdocdate IS NOT INITIAL.
            SPLIT ls_payload-data-transdocdate AT '/' INTO DATA(lv_tdd) DATA(lv_tmm) DATA(lv_tyyyy).
            DATA(lv_trn_date) = |{ lv_tyyyy }{ lv_tmm }{ lv_tdd }|.
            lv_transportdate = lv_trn_date.
          ENDIF.

          ls_irn_ewaybill = VALUE #(

                client                  = sy-mandt
                inv_uuid                = lv_uuid
                actionname              = is_header-action
                invoice                 = |{ is_payload-billingdocument ALPHA = IN }|
                status                  = COND char1( WHEN ls_ewb_response-status = '1' THEN 'S' ELSE 'E' )
                postingdate             = lv_ewbdate
                postingtime             = lv_ewbtime
                ewaybillno              = ls_ewb_response-data-ewaybillno
                ewaybillvalidtilldate   = lv_validdate
                ewaybillvalidtilltime   = lv_validtime
                modeoftransport         = ls_payload-data-transmode
                vehicletype             = ls_payload-data-vehicletype
                distance                = ls_payload-data-transdistance
                transportdocumentnumber = ls_payload-data-transdocno
                transportdocumentdate   = lv_transportdate
                transportergstin        = ls_payload-data-transporterid
                transporter             = ls_payload-data-transportername
                vehiclenumber           = ls_payload-data-vehicleno
                requestjson             = is_payload-payload
                responsejson            = lv_text
                actiondescription       = 'Generate Standalone E-Way Bill'
                createdat               = lv_timestamp
                createdby               = lv_user
                lastchangedat           = lv_timestamp
                lastchangedby           = lv_user
                locallastchangedat      = lv_timestamp

          ).

          INSERT zdt_irn_ewaybill FROM @ls_irn_ewaybill.

        ENDIF.


        IF ls_ewb_response-status = '1'.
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
