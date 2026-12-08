    CLASS zcl_ewaybillwithirn DEFINITION
  PUBLIC
  CREATE PUBLIC .

      PUBLIC SECTION.

        INTERFACES: if_http_service_extension,
          if_oo_adt_classrun.

        TYPES: BEGIN OF ty_payload,
                 billingdocument TYPE string,
                 plantgstin      TYPE string,
                 irn             TYPE string,
                 payload         TYPE string,
               END OF ty_payload.

        METHODS:
          generate_ewaybill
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



CLASS ZCL_EWAYBILLWITHIRN IMPLEMENTATION.


      METHOD if_oo_adt_classrun~main.

*    SELECT SINGLE *
*        FROM zdt_irn_ewaybill
*        WHERE inv_uuid = '42010A0BC8E01FE1AB816CFD9E71416B'
*            AND actionname = 'GENERATEEWB'
*        INTO @DATA(ls_irn).
*
**    ls_irn-ewaybillno            = '201010605122'.
**    ls_irn-postingdate           = '20260909'. "2026-09-09 12:06:00
**    ls_irn-postingtime           = '120600'.
**    ls_irn-ewaybillvalidtilldate = '20260912'."2026-09-12 23:59:00
**    ls_irn-ewaybillvalidtilltime = '235900'.
**    ls_irn-modeoftransport       = '1'.
**    ls_irn-vehicletype           = 'R'.
**    ls_irn-distance              = '0'.
*    ls_irn-irn = '57ae06799144da4e75bd8975efe99de57c3ad7a5a599d96efa7048744e2a17a3'.
*    MODIFY zdt_irn_ewaybill FROM @ls_irn.
*
*
*
*
*
*
*
*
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
*                                        url               = 'https://qa.gsthero.com/einvoice/v1.03/invoice/ewaybill'
*                                        gstin             = '05AALFP1139Q003'
*                                        action            = 'GENERATEEWB'
*                                        x_connector_token = lv_x_con_token
*                                        bearer_token      = ls_success_token-access_token ).
*
*    DATA: ls_payload TYPE ty_payload.
*    ls_payload-billingdocument = ''.
*    ls_payload-irn             = ''.
*    ls_payload-payload         = lv_body.
*
*    generate_ewaybill(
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

        " ---- Mandatory: IRN must be present, EWB cannot be generated without it ----
*    IF ls_payload-irn IS INITIAL.
*      response->set_status( i_code = 400 ).
*      response->set_text( |INVALID_PAYLOAD: IRN missing for Doc { ls_payload-billingdocument }| ).
*      RETURN.
*    ENDIF.

        IF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' ) AND ls_payload-plantgstin <> '27AAGCR7050Q1ZQ'.
          lv_gstin = '27AAGCR7050Q1ZQ'.
        ELSE.
          lv_gstin = ls_payload-plantgstin.
        ENDIF.

        IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.
          lv_url      = 'https://qa.gsthero.com/einvoice/v1.03/invoice/ewaybill'.
          lv_auth_url = 'https://qa.gsthero.com/einvoice/v1.03/authentication'.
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
                                            action            = 'GENERATEEWB'
                                            x_connector_token = lv_x_con_token
                                            bearer_token      = ls_success_token-access_token ).

        generate_ewaybill(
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


      METHOD generate_ewaybill.

        DATA: ls_irn_ewaybill TYPE zdt_irn_ewaybill.

        DATA: lv_timestamp TYPE timestampl.
        GET TIME STAMP FIELD lv_timestamp.
        DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

        TYPES:
          BEGIN OF ty_ewb_data,
            ewbno        TYPE string,
            ewbdt        TYPE string,
            ewbvalidtill TYPE string,
          END OF ty_ewb_data,

          BEGIN OF ty_error,
            errorcodes TYPE string,
            errormsg   TYPE string,
          END OF ty_error,

          ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,

          BEGIN OF ty_ewb_response,
            data   TYPE ty_ewb_data,
            status TYPE string,
            error  TYPE ty_t_error,
          END OF ty_ewb_response.

        TYPES:
          BEGIN OF ty_ewb_request_data,
            irn        TYPE string,
            transid    TYPE string,
            transname  TYPE string,
            transdocno TYPE string,
            transdocdt TYPE string,
            transmode  TYPE string,
            distance   TYPE i,
            vehtype    TYPE string,
            vehno      TYPE string,
          END OF ty_ewb_request_data,

          BEGIN OF ty_ewb_request,
            action TYPE string,
            data   TYPE ty_ewb_request_data,
          END OF ty_ewb_request.

        DATA: lv_json         TYPE string,
              ls_ewb_response TYPE ty_ewb_response,
              ls_payload      TYPE ty_ewb_request.

        DATA lv_ewbdate TYPE d.
        DATA lv_validdate TYPE d.
        DATA lv_transportdate TYPE d.
        DATA lv_ewbtime TYPE t.
        DATA lv_validtime TYPE t.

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



            IF ls_ewb_response-data-ewbdt IS NOT INITIAL.
              SPLIT ls_ewb_response-data-ewbdt AT space INTO DATA(lv_ewb_dt) DATA(lv_ewb_tm).
              REPLACE ALL OCCURRENCES OF '-' IN lv_ewb_dt WITH ''.
              REPLACE ALL OCCURRENCES OF ':' IN lv_ewb_tm WITH ''.
              lv_ewbdate = lv_ewb_dt.
              lv_ewbtime = lv_ewb_tm.
            ENDIF.

            IF ls_ewb_response-data-ewbvalidtill IS NOT INITIAL.
              SPLIT ls_ewb_response-data-ewbvalidtill AT space INTO DATA(lv_valid_dt) DATA(lv_valid_tm).
              REPLACE ALL OCCURRENCES OF '-' IN lv_valid_dt WITH ''.
              REPLACE ALL OCCURRENCES OF ':' IN lv_valid_tm WITH ''.
              lv_validdate = lv_valid_dt.
              lv_validtime = lv_valid_tm.
            ENDIF.


            IF ls_ewb_response IS NOT INITIAL.
              CLEAR ls_irn_ewaybill.

              IF ls_payload-data-transdocdt IS NOT INITIAL.
                SPLIT ls_payload-data-transdocdt AT '/' INTO DATA(lv_dd) DATA(lv_mm) DATA(lv_yyyy).
                DATA(lv_trn_date) = |{ lv_yyyy }{ lv_mm }{ lv_dd }|.
                lv_transportdate = lv_trn_date.
              ENDIF.

              ls_irn_ewaybill = VALUE #(

                    client                  = sy-mandt
                    inv_uuid                = lv_uuid
                    actionname              = is_header-action
                    irn                     = ls_payload-data-irn
                    invoice                 = |{ is_payload-billingdocument ALPHA = IN }|
                    status                  = COND char1( WHEN ls_ewb_response-status = '1' THEN 'S' ELSE 'E' )
                    postingdate             = lv_ewbdate
                    postingtime             = lv_ewbtime
                    ewaybillno              = ls_ewb_response-data-ewbno
                    ewaybillvalidtilldate   = lv_validdate
                    ewaybillvalidtilltime   = lv_validtime
                    modeoftransport         = ls_payload-data-transmode
                    vehicletype             = ls_payload-data-vehtype
                    distance                = ls_payload-data-distance
                    transportdocumentnumber = ls_payload-data-transdocno
                    transportdocumentdate   = lv_transportdate
                    transportergstin        = ls_payload-data-transid
                    transporter             = ls_payload-data-transname
                    vehiclenumber           = ls_payload-data-vehno
                    requestjson             = is_payload-payload
                    responsejson            = lv_text
                    actiondescription       = 'Generate E-Way Bill with IRN'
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
