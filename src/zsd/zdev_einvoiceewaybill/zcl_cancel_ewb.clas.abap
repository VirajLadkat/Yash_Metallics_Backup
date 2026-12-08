CLASS zcl_cancel_ewb DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_payload,
             irn             TYPE string,
             billingdocument TYPE string,
             gstin           TYPE string,
             canceltype      TYPE string,
             payload         TYPE string,
           END OF ty_payload.
  PROTECTED SECTION.
  PRIVATE SECTION.

    METHODS: cancel_ewb
      IMPORTING
        is_header  TYPE zstr_authheader
        is_payload TYPE ty_payload
      EXPORTING
        ev_success TYPE string
        ev_error   TYPE string.
ENDCLASS.



CLASS ZCL_CANCEL_EWB IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA: ls_payload  TYPE ty_payload,
          lv_gstin    TYPE stcd3,
          lv_url      TYPE string,
          lv_auth_url TYPE string,
          lv_action   TYPE string.

    DATA: ls_gspdata     TYPE zdt_gspprtnr_crd,
          lv_x_con_token TYPE string.

    DATA(lo_einv_authenticate) = NEW zcl_einv_authenticate( ).

    DATA(lv_payload) = request->get_text( ).

    TRY.
        xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
      CATCH cx_root INTO DATA(lx_json_err).
        DATA(lv_pld_error) = lx_json_err->get_text( ).
    ENDTRY.

    IF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' )
        AND ls_payload-gstin <> '27AAGCR7050Q1ZQ'
        AND ls_payload-canceltype = 'IRN'.
      lv_gstin = '27AAGCR7050Q1ZQ'.
    ELSEIF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' )
        AND ls_payload-canceltype = 'EWB'.
      lv_gstin = '27AACCK4472B1ZS'.
    ELSE.
      lv_gstin = ls_payload-gstin.
    ENDIF.

    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.

      IF ls_payload-canceltype = 'IRN'.

        CLEAR: lv_url, lv_auth_url,lv_action.
        lv_url      = 'https://qa.gsthero.com/einvoice/v1.03/invoice/cancelewb'.
        lv_auth_url = 'https://qa.gsthero.com/einvoice/v1.03/authentication'.
        lv_action = 'CANCELEWB'.

      ELSEIF ls_payload-canceltype = 'EWB'.

        CLEAR: lv_url, lv_auth_url, lv_action.
        lv_url      = 'https://qa.gsthero.com/ewb/enc/v1.03/ewayapi'.
        lv_auth_url = 'https://qa.gsthero.com/ewb/enc/v1.03/authentication'.
        lv_action = 'CANEWB'.

      ENDIF.
    ENDIF.

    DATA(lv_global_now) = utclong_current( ).

    CONVERT UTCLONG lv_global_now
            TIME ZONE 'INDIA'
            INTO DATE DATA(lv_date)
                 TIME DATA(lv_time).
    DATA(lv_timestamp_str) = |{ lv_date }{ lv_time }|.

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

    lv_x_con_token = |testerpclient:{ lv_timestamp_str }:{ ls_gspdata-gstin }|.

    lo_einv_authenticate->generate_token(
        EXPORTING
            is_gspdata     = ls_gspdata
            iv_x_con_token = lv_x_con_token
            iv_url         = lv_auth_url
        IMPORTING
              es_success = DATA(ls_success_token)
              es_error   = DATA(ls_error_token)
      ).

    IF ls_success_token-access_token IS INITIAL.
      response->set_status( i_code = 500 ).
      response->set_text( |AUTH_FAILED: { ls_error_token-error } { ls_error_token-message }| ).
      RETURN.
    ENDIF.

    DATA(ls_header) = VALUE zstr_authheader(
                                            url               = lv_url
                                            gstin             = ls_gspdata-gstin
                                            action            = lv_action
                                            x_connector_token = lv_x_con_token
                                            bearer_token      = ls_success_token-access_token
        ).

    cancel_ewb(
        EXPORTING
            is_header  = ls_header
            is_payload = ls_payload
        IMPORTING
            ev_success = DATA(lv_success)
            ev_error   = DATA(lv_error)
    ).

    IF lv_success IS INITIAL.
      response->set_status( i_code = 500 ).
      response->set_text( lv_error ).
    ELSE.
      response->set_status( i_code = 201 ).
      response->set_text( lv_success ).
    ENDIF.

  ENDMETHOD.


  METHOD cancel_ewb.

    TYPES: BEGIN OF ty_data,
             ewaybillno TYPE string,
             canceldate TYPE string,
           END OF ty_data,

           BEGIN OF ty_error,
             errorcodes TYPE string,
             errormsg   TYPE string,
           END OF ty_error,

           ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,

           BEGIN OF ty_cancelewb_res,
             data   TYPE ty_data,
             status TYPE string,
             error  TYPE ty_t_error,
           END OF ty_cancelewb_res,

           BEGIN OF ty_pl_data,
             ewbno         TYPE string,
             cancelrsncode TYPE string,
             cancelrmrk    TYPE string,
           END OF ty_pl_data,

           BEGIN OF ty_cnl_payload,
             action TYPE string,
             data   TYPE ty_pl_data,
           END OF ty_cnl_payload.

    DATA: ls_cancelewb_res TYPE ty_cancelewb_res,
          ls_cnl_payload   TYPE ty_cnl_payload,
          lv_cancel_date   TYPE d,
          lv_cancel_time   TYPE t.

    DATA: ls_irn_ewaybill TYPE zdt_irn_ewaybill.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    TRY.
        TRY.
            xco_cp_json=>data->from_string( is_payload-payload )->write_to( REF #( ls_cnl_payload ) ).
          CATCH cx_root INTO DATA(lx_json_err1).
            DATA(lv_error1) = lx_json_err1->get_text( ).
        ENDTRY.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( is_header-url ).

        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).

        DATA(lo_request) = lo_http_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'Content-Type'           i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Accept'                 i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'action'                 i_value = is_header-action ).
        lo_request->set_header_field( i_name = 'gstin'                  i_value = is_header-gstin ).
        lo_request->set_header_field( i_name = 'X-Connector-Auth-Token' i_value = is_header-x_connector_token ).

        lo_request->set_authorization_bearer( is_header-bearer_token ).

        lo_request->set_content_type( 'application/json' ).
        lo_request->set_text( is_payload-payload ).

        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).

        DATA(ls_status) = lo_response->get_status( ).
        DATA(lv_text)   = lo_response->get_text( ).

        lo_http_client->close( ).

        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        TRY.
            xco_cp_json=>data->from_string( lv_text )->write_to( REF #( ls_cancelewb_res ) ).
          CATCH cx_root INTO DATA(lx_json_err).
            DATA(lv_error) = lx_json_err->get_text( ).
        ENDTRY.

        " cancelDate format from API: DD/MM/YYYY HH:MM:SS AM/PM
        IF ls_cancelewb_res-data-canceldate IS NOT INITIAL.

          SPLIT ls_cancelewb_res-data-canceldate AT space INTO
                DATA(lv_cnl_dt) DATA(lv_cnl_tm) DATA(lv_ampm).

          SPLIT lv_cnl_dt AT '/' INTO DATA(lv_dd) DATA(lv_mm) DATA(lv_yyyy).
          lv_cancel_date = |{ lv_yyyy }{ lv_mm }{ lv_dd }|.

          SPLIT lv_cnl_tm AT ':' INTO DATA(lv_hh) DATA(lv_min) DATA(lv_ss).

          IF lv_ampm IS NOT INITIAL.
            IF lv_ampm = 'PM' AND lv_hh <> '12'.
              lv_hh = |{ lv_hh + 12 }|.
            ELSEIF lv_ampm = 'AM' AND lv_hh = '12'.
              lv_hh = '00'.
            ENDIF.
          ENDIF.
          lv_cancel_time = |{ lv_hh }{ lv_min }{ lv_ss }|.

        ENDIF.

        IF ls_cancelewb_res IS NOT INITIAL.
          CLEAR ls_irn_ewaybill.

          ls_irn_ewaybill = VALUE #(
              client                = sy-mandt
              inv_uuid              = lv_uuid
              actionname            = is_header-action
              irn                   = is_payload-irn
              status                = COND char1(
                                            WHEN ls_cancelewb_res-status = '1'
                                                THEN 'S'
                                                ELSE 'E' )
              ewaybillno            = ls_cancelewb_res-data-ewaybillno
              invoice               = |{ is_payload-billingdocument ALPHA = IN }|
              postingdate           = lv_cancel_date
              postingtime           = lv_cancel_time
              requestjson           = is_payload-payload
              responsejson          = lv_text
              cancelcode            = ls_cnl_payload-data-cancelrsncode
              cancelremark          = ls_cnl_payload-data-cancelrmrk
              actiondescription     = 'Cancel E-Way Bill'
              createdat             = lv_timestamp
              createdby             = lv_user
              lastchangedat         = lv_timestamp
              lastchangedby         = lv_user
              locallastchangedat    = lv_timestamp
          ).

          INSERT zdt_irn_ewaybill FROM @ls_irn_ewaybill.

        ENDIF.

        IF ls_cancelewb_res-status = '1'.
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
