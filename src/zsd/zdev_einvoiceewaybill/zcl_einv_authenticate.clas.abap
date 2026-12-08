CLASS zcl_einv_authenticate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

    METHODS: generate_token
      IMPORTING
        is_gspdata     TYPE zdt_gspprtnr_crd
        iv_x_con_token TYPE string
        iv_url         TYPE string
      EXPORTING
        es_success     TYPE zstr_authsuccess
        es_error       TYPE zstr_autherro.

  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: authenticate
      IMPORTING
        is_header  TYPE zstr_authheader
        is_body    TYPE zstr_authbody
      EXPORTING
        es_success TYPE zstr_authsuccess
        es_error   TYPE zstr_autherro.

    METHODS get_auth_token
      IMPORTING
        is_gspdata      TYPE zdt_gspprtnr_crd
        iv_x_con_token  TYPE string
      EXPORTING
        ev_bearer_token TYPE zdt_authtoken-token
        es_error        TYPE zstr_autherro.

    METHODS token_needs_refresh
      IMPORTING
        is_success     TYPE zstr_authsuccess
        is_error       TYPE zstr_autherro
      RETURNING
        VALUE(rv_need) TYPE abap_bool.
ENDCLASS.



CLASS ZCL_EINV_AUTHENTICATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: lv_date       TYPE d,
          lv_time       TYPE t,
          lv_timestamp  TYPE timestampl,
          lv_local_date TYPE d,
          lv_local_time TYPE t,
          lv_url        TYPE string.

    TRY.
        lv_date = cl_abap_context_info=>get_system_date( ).
        lv_time = cl_abap_context_info=>get_system_time( ).
        DATA(lv_tzone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
    ENDTRY.

    CONVERT DATE lv_date TIME lv_time
            INTO TIME STAMP lv_timestamp TIME ZONE 'UTC'.

    CONVERT TIME STAMP lv_timestamp TIME ZONE lv_tzone
            INTO DATE lv_local_date TIME lv_local_time.

    DATA(lv_phase) = ( CONV i( lv_local_time+0(2) ) DIV 4 ) + 1.

    SELECT SINGLE FROM zdt_authtoken
        FIELDS
            cnrt_date,
            phase,
            token
        WHERE cnrt_date = @lv_date
        AND phase = @lv_phase
    INTO @DATA(ls_authtoken).

    DATA(lv_bearer_token) = ls_authtoken-token.

    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
      lv_url = 'https://qa.gsthero.com/einvoice/v1.03/authentication'.
    ENDIF.

    DATA(ls_header) = VALUE zstr_authheader(
                         url               = lv_url
                         gstin             = '05AALFP1139Q003'
                         action            = 'ACCESSTOKEN'
                         x_connector_token = 'testerpclient:20180519134451:05AALFP1139Q003'
                         bearer_token      = lv_bearer_token ).

    DATA(ls_body) = VALUE zstr_authbody(
                       action   = 'ACCESSTOKEN'
                       username = 'perennialsys_UK'
                       password = 'Pere@123' ).

    TRY.
        authenticate(
          EXPORTING is_header  = ls_header
                    is_body    = ls_body
          IMPORTING es_success = DATA(ls_success)
                    es_error   = DATA(ls_error) ).

        out->write( ls_success ).
        out->write( ls_error ).

      CATCH cx_static_check INTO DATA(lx_main).
        out->write( lx_main->get_text( ) ).
    ENDTRY.
  ENDMETHOD.


  METHOD generate_token.
    DATA: lv_date            TYPE d,
          lv_time            TYPE t,
          lv_timestamp       TYPE timestampl,
          lv_local_date      TYPE d,
          lv_local_time      TYPE t,
          lv_bearer_token    TYPE zdt_authtoken-token,
          lv_refreshed_token TYPE zdt_authtoken-token,
          lv_url             TYPE string,
          lv_lock_held       TYPE abap_bool,
          lo_lock            TYPE REF TO if_abap_lock_object.

    CLEAR: es_success, es_error.

    TRY.
        lv_date = cl_abap_context_info=>get_system_date( ).
        lv_time = cl_abap_context_info=>get_system_time( ).
        DATA(lv_tzone) = cl_abap_context_info=>get_user_time_zone( ).
      CATCH cx_abap_context_info_error.
    ENDTRY.

    CONVERT DATE lv_date TIME lv_time
            INTO TIME STAMP lv_timestamp TIME ZONE 'UTC'.

    CONVERT TIME STAMP lv_timestamp TIME ZONE lv_tzone
            INTO DATE lv_local_date TIME lv_local_time.

    DATA(lv_phase) = ( CONV i( lv_local_time+0(2) ) DIV 4 ) + 1.

    SELECT SINGLE FROM zdt_authtoken
        FIELDS
            cnrt_date,
            phase,
            token
        WHERE cnrt_date = @lv_date
        AND phase = @lv_phase
        AND gstin = @is_gspdata-gstin
    INTO @DATA(ls_authtoken).

    IF ls_authtoken-token IS INITIAL.
      WAIT UP TO 1 SECONDS.
      get_auth_token(
        EXPORTING
            is_gspdata     = is_gspdata
            iv_x_con_token = iv_x_con_token
        IMPORTING
            ev_bearer_token = lv_bearer_token
            es_error        = es_error ).
    ELSE.
      lv_bearer_token = ls_authtoken-token.
    ENDIF.

    IF lv_bearer_token IS INITIAL.
      IF es_error-message IS INITIAL.
        es_error-error   = 'NO_TOKEN'.
        es_error-message = 'GSP bearer token is initial'.
      ENDIF.
      RETURN.
    ENDIF.

*    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
*      lv_url = 'https://qa.gsthero.com/einvoice/v1.03/authentication'.
*    ENDIF.

    DATA(ls_header_inv) = VALUE zstr_authheader(
                                    url               = iv_url
                                    gstin             = is_gspdata-gstin
                                    action            = 'ACCESSTOKEN'
                                    x_connector_token = condense( iv_x_con_token )
                                    bearer_token      = lv_bearer_token ).

    DATA(ls_body_inv)   = VALUE zstr_authbody(
                                    action   = 'ACCESSTOKEN'
                                    username = is_gspdata-einv_userid
                                    password = is_gspdata-einv_password ).

    TRY.
        WAIT UP TO 1 SECONDS.
        authenticate(
          EXPORTING
              is_header  = ls_header_inv
              is_body    = ls_body_inv
          IMPORTING
              es_success = es_success
              es_error   = es_error ).

        IF es_success-access_token IS INITIAL AND lv_bearer_token IS NOT INITIAL
           AND ( es_error IS INITIAL OR es_error-status = '1' ).
          CLEAR es_error.
          es_success-access_token = lv_bearer_token.
        ENDIF.

        IF token_needs_refresh( is_success = es_success is_error = es_error ) = abap_true.

          TRY.
              lo_lock = cl_abap_lock_object_factory=>get_instance( iv_name = 'EZDT_AUTHTOKEN' ).
              lo_lock->enqueue(
                  it_parameter = VALUE #( ( name = 'GSTIN' value = REF #( is_gspdata-gstin ) ) )
                  _wait        = abap_true ).
              lv_lock_held = abap_true.
            CATCH cx_abap_foreign_lock cx_abap_lock_failure.
              lv_lock_held = abap_false.
          ENDTRY.

          SELECT SINGLE FROM zdt_authtoken
              FIELDS token
              WHERE cnrt_date = @lv_date
              AND phase       = @lv_phase
              AND gstin       = @is_gspdata-gstin
          INTO @lv_refreshed_token.

          IF sy-subrc = 0 AND lv_refreshed_token IS NOT INITIAL
             AND lv_refreshed_token <> lv_bearer_token.
            lv_bearer_token = lv_refreshed_token.
          ELSE.
            CLEAR es_error.
            WAIT UP TO 1 SECONDS.
            get_auth_token(
              EXPORTING
                  is_gspdata     = is_gspdata
                  iv_x_con_token = iv_x_con_token
              IMPORTING
                  ev_bearer_token = lv_bearer_token
                  es_error        = es_error ).
          ENDIF.

          IF lv_lock_held = abap_true.
            TRY.
                lo_lock->dequeue(
                    it_parameter = VALUE #( ( name = 'GSTIN' value = REF #( is_gspdata-gstin ) ) ) ).
              CATCH cx_abap_lock_failure INTO DATA(lx_dequeue_fail).
                DATA(lv_dq_fail) = lx_dequeue_fail->get_text( ).
            ENDTRY.
            lv_lock_held = abap_false.
          ENDIF.

          IF lv_bearer_token IS NOT INITIAL.
            WAIT UP TO 1 SECONDS.
            ls_header_inv-bearer_token = lv_bearer_token.
            CLEAR: es_success, es_error.
            TRY.
                authenticate(
                  EXPORTING
                      is_header  = ls_header_inv
                      is_body    = ls_body_inv
                  IMPORTING
                      es_success = es_success
                      es_error   = es_error ).
              CATCH cx_static_check INTO DATA(lx_retry).
                es_error-message = lx_retry->get_text( ).
            ENDTRY.

            IF es_success-access_token IS INITIAL AND lv_bearer_token IS NOT INITIAL
               AND ( es_error IS INITIAL OR es_error-status = '1' ).
              CLEAR es_error.
              es_success-access_token = lv_bearer_token.
            ENDIF.
          ENDIF.

        ENDIF.

      CATCH cx_static_check INTO DATA(lx_main_inv).
        es_error-message = lx_main_inv->get_text( ).

        IF lv_lock_held = abap_true.
          TRY.
              lo_lock->dequeue(
                  it_parameter = VALUE #( ( name = 'GSTIN' value = REF #( is_gspdata-gstin ) ) ) ).
            CATCH cx_abap_lock_failure INTO DATA(lx_abap_lock_failure).
              DATA(lv_lock_error) = lx_abap_lock_failure->get_text( ).
          ENDTRY.
        ENDIF.
    ENDTRY.

  ENDMETHOD.


  METHOD token_needs_refresh.
    rv_need = abap_false.
    IF is_success-access_token IS NOT INITIAL.
      RETURN.
    ENDIF.
    IF is_error-status = '0'.
      RETURN.
    ENDIF.
    IF is_error-status = 401
    OR is_error-error   CS 'invalid_token'
    OR is_error-error   CS 'PARSE_ERROR'
    OR is_error-error   CS 'NON_JSON'
    OR is_error-error   CS 'EMPTY_RESPONSE'
    OR is_error-error   CS 'HTTP_ERROR'
    OR is_error-error   CS 'NO_URL'
    OR is_error-message CS 'invalid'
    OR is_error-message CS 'expired'
    OR is_error-message CS 'not wellformed'.
      rv_need = abap_true.
    ENDIF.
  ENDMETHOD.


  METHOD get_auth_token.

    DATA(lo_gen_authtoken) = NEW zcl_gen_authtoken( ).
    DATA(lv_clientdata)    = |{ is_gspdata-client_id }:{ is_gspdata-client_secret }|.
    DATA(lv_base64_encoded) = cl_web_http_utility=>encode_base64( unencoded = lv_clientdata ).
    DATA: lv_url TYPE string.

    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
      lv_url = 'https://qa.gsthero.com/auth-server/oauth/token'.
    ENDIF.

    DATA(ls_header) = VALUE zstr_authheader(
                                   url        = lv_url
                                   gstin      = is_gspdata-gstin
                                   authbase64 = lv_base64_encoded ).

    DATA(ls_body) = VALUE zstr_authbody(
                       grant_type = 'password'
                       username   = is_gspdata-username
                       password   = is_gspdata-password
                       client_id  = is_gspdata-client_id
                       schope     = '' ).

    TRY.
        lo_gen_authtoken->generate_token(
          EXPORTING is_header  = ls_header
                    is_body    = ls_body
          IMPORTING es_success = DATA(ls_success)
                    es_error   = es_error ).

        ev_bearer_token = ls_success-access_token.
      CATCH cx_static_check INTO DATA(lx_main).
        es_error-message = lx_main->get_text( ).
    ENDTRY.

  ENDMETHOD.


  METHOD authenticate.

    TYPES: BEGIN OF ty_unauth_error,
             error             TYPE string,
             error_description TYPE string,
           END OF ty_unauth_error.

    TYPES: BEGIN OF ty_biz_errdetail,
             errorcodes TYPE string,
             errormsg   TYPE string,
           END OF ty_biz_errdetail.

    TYPES: BEGIN OF ty_auth_data,
             authtoken   TYPE string,
             sek         TYPE string,
             tokenexpiry TYPE string,
           END OF ty_auth_data.

    TYPES: BEGIN OF ty_auth_resp,
             status            TYPE string,
             data              TYPE ty_auth_data,
             access_token      TYPE string,
             error             TYPE STANDARD TABLE OF ty_biz_errdetail WITH EMPTY KEY,
             error_description TYPE string,
           END OF ty_auth_resp.

    TYPES: BEGIN OF ty_auth_req,
             action   TYPE string,
             username TYPE string,
             password TYPE string,
           END OF ty_auth_req.

    CLEAR: es_success, es_error.

    TRY.
        IF is_header-url IS INITIAL.
          es_error-status  = '998'.
          es_error-error   = 'NO_URL'.
          es_error-message = 'Authentication URL is initial'.
          RETURN.
        ENDIF.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( is_header-url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'Content-Type'           i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'gstin'                  i_value = is_header-gstin ).
        lo_request->set_header_field( i_name = 'Accept'                 i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'action'                 i_value = is_header-action ).
        lo_request->set_header_field( i_name = 'X-Connector-Auth-Token' i_value = condense( is_header-x_connector_token ) ).
        lo_request->set_authorization_bearer( is_header-bearer_token ).

        DATA(ls_req)  = VALUE ty_auth_req(
                            action   = is_body-action
                            username = is_body-username
                            password = is_body-password ).
        DATA(lv_body) = xco_cp_json=>data->from_abap( ls_req )->apply(
                          VALUE #( ( xco_cp_json=>transformation->underscore_to_camel_case ) )
                        )->to_string( ).

        lo_request->set_content_type( 'application/json' ).
        lo_request->set_text( lv_body ).

        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)   = lo_response->get_status( ).
        DATA(lv_code)     = ls_status-code.
        DATA(lv_text)     = lo_response->get_text( ).
        lo_http_client->close( ).

        DATA(lv_trim) = condense( lv_text ).

        IF lv_code = 401.
          es_error-status = lv_code.
          es_error-error  = 'invalid_token'.
          IF lv_trim IS NOT INITIAL AND ( lv_trim+0(1) = '{' OR lv_trim+0(1) = '[' ).
            DATA(ls_unauth) = VALUE ty_unauth_error( ).
            xco_cp_json=>data->from_string( lv_trim )->write_to( REF #( ls_unauth ) ).
            IF ls_unauth-error IS NOT INITIAL.
              es_error-error = ls_unauth-error.
            ENDIF.
            es_error-message = ls_unauth-error_description.
          ELSE.
            es_error-message = COND #( WHEN lv_trim IS NOT INITIAL THEN lv_trim ELSE ls_status-reason ).
          ENDIF.
          RETURN.
        ENDIF.

        IF lv_trim IS INITIAL OR ( lv_trim+0(1) <> '{' AND lv_trim+0(1) <> '[' ).
          es_error-status  = lv_code.
          es_error-error   = COND #( WHEN lv_trim IS INITIAL THEN 'EMPTY_RESPONSE' ELSE 'NON_JSON' ).
          es_error-message = COND #( WHEN lv_trim IS INITIAL
                                     THEN |HTTP { lv_code } { ls_status-reason }|
                                     ELSE lv_trim ).
          RETURN.
        ENDIF.

        DATA(ls_resp) = VALUE ty_auth_resp( ).
        xco_cp_json=>data->from_string( lv_trim )->write_to( REF #( ls_resp ) ).

        IF ls_resp-access_token IS NOT INITIAL.
          es_success-access_token = ls_resp-access_token.
          RETURN.
        ENDIF.

        IF ls_resp-status = '1' OR ls_resp-data-authtoken IS NOT INITIAL.
          es_success-access_token = ls_resp-data-authtoken.
          RETURN.
        ENDIF.

        es_error-status = COND #( WHEN ls_resp-status IS NOT INITIAL THEN ls_resp-status ELSE lv_code ).
        IF ls_resp-error IS NOT INITIAL.
          es_error-error   = ls_resp-error[ 1 ]-errorcodes.
          es_error-message = ls_resp-error[ 1 ]-errormsg.
        ELSEIF ls_resp-error_description IS NOT INITIAL.
          es_error-error   = COND #( WHEN ls_resp-access_token IS INITIAL AND lv_code <> 200
                                     THEN 'AUTH_ERROR'
                                     ELSE 'AUTH_ERROR' ).
          es_error-message = ls_resp-error_description.
        ELSE.
          es_error-error   = 'AUTH_ERROR'.
          es_error-message = lv_trim.
        ENDIF.

      CATCH cx_web_http_client_error INTO DATA(lx_http).
        es_error-status  = '999'.
        es_error-error   = 'HTTP_ERROR'.
        es_error-message = lx_http->get_text( ).

      CATCH cx_root INTO DATA(lx_root).
        es_error-status  = '998'.
        es_error-error   = 'PARSE_ERROR'.
        es_error-message = lx_root->get_text( ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
