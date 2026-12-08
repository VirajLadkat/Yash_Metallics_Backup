CLASS zcl_gen_authtoken DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES: if_oo_adt_classrun.
    METHODS: generate_token
      IMPORTING is_header  TYPE zstr_authheader
                is_body    TYPE zstr_authbody
      EXPORTING es_success TYPE zstr_authsuccess
                es_error   TYPE zstr_autherro
      RAISING   cx_root.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_gen_authtoken IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
*    DELETE FROM zdt_authtoken.
    DATA(ls_header) = VALUE zstr_authheader(
                               url        = 'https://qa.gsthero.com/auth-server/oauth/token'
                               gstin      = '05AALFP1139Q003'
                               authbase64 = 'dGVzdGVycGNsaWVudDpBZG1pbkAxMjM=' ).

    DATA(ls_body) = VALUE zstr_authbody(
                       grant_type = 'password'
                       username   = 'erp1@perennialsys.com'
                       password   = 'einv12345'
                       client_id  = 'testerpclient'
                       schope     = '' ).

    TRY.
        generate_token(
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
    DATA: ls_authtoken TYPE zdt_authtoken.

    DATA: lv_date       TYPE d,
          lv_time       TYPE t,
          lv_timestamp  TYPE timestampl,
          lv_local_date TYPE d,
          lv_local_time TYPE t.

    CLEAR: es_success, es_error.

    TRY.
        IF is_header-url IS INITIAL.
          es_error-status  = '998'.
          es_error-error   = 'NO_URL'.
          es_error-message = 'OAuth URL is initial'.
          RETURN.
        ENDIF.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( is_header-url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'Content-Type'  i_value = 'application/x-www-form-urlencoded' ).
        lo_request->set_header_field( i_name = 'gstin'         i_value = is_header-gstin                     ).
        lo_request->set_header_field( i_name = 'Accept'        i_value = 'application/json'                  ).
        lo_request->set_header_field( i_name = 'Authorization' i_value = |Basic { is_header-authbase64 }|    ).

        lo_request->set_form_field( i_name = 'grant_type' i_value = is_body-grant_type ).
        lo_request->set_form_field( i_name = 'username'   i_value = is_body-username   ).
        lo_request->set_form_field( i_name = 'password'   i_value = is_body-password   ).
        lo_request->set_form_field( i_name = 'client_id'  i_value = is_body-client_id  ).
        lo_request->set_form_field( i_name = 'scope'      i_value = is_body-schope     ).

        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)   = lo_response->get_status( ).
        DATA(lv_code)     = ls_status-code.
        DATA(lv_text)     = lo_response->get_text( ).
        lo_http_client->close( ).

        DATA(lv_trim) = condense( lv_text ).

        IF lv_trim IS INITIAL OR ( lv_trim+0(1) <> '{' AND lv_trim+0(1) <> '[' ).
          es_error-status  = lv_code.
          es_error-error   = COND #( WHEN lv_code = 401 THEN 'invalid_token' ELSE 'NON_JSON' ).
          es_error-message = COND #( WHEN lv_trim IS INITIAL
                                     THEN |HTTP { lv_code } { ls_status-reason }|
                                     ELSE lv_trim ).
        ELSEIF lv_code = 200.
          xco_cp_json=>data->from_string( lv_trim )->write_to( REF #( es_success ) ).
        ELSE.
          xco_cp_json=>data->from_string( lv_trim )->write_to( REF #( es_error ) ).
          IF es_error-status IS INITIAL.
            es_error-status = lv_code.
          ENDIF.
          IF es_error-error IS INITIAL AND lv_code = 401.
            es_error-error = 'invalid_token'.
          ENDIF.
          IF es_error-message IS INITIAL.
            es_error-message = ls_status-reason.
          ENDIF.
        ENDIF.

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

        ls_authtoken-cnrt_date   = lv_date.
        ls_authtoken-status_code = lv_code.
        ls_authtoken-phase       = lv_phase.
        ls_authtoken-token       = es_success-access_token.
        ls_authtoken-error       = es_error-error.
        ls_authtoken-message     = es_error-message.
        ls_authtoken-response    = lv_text.
        ls_authtoken-gstin       = is_header-gstin.

        IF ls_authtoken-token IS NOT INITIAL.
          MODIFY zdt_authtoken FROM @ls_authtoken.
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
