CLASS zcl_update_ewaybill DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES:BEGIN OF ty_payload,
            billingdocument    TYPE string,
            plantgstin         TYPE string,
            irn                TYPE string,
            updatetype         TYPE string,
            fortype            TYPE string,
            type               TYPE string,   " V = Vehicle, T = Transporter, B = Both
            transportergstin   TYPE string,   " Transporter GSTIN / TRANSIN
            transporter        TYPE string,   " Transporter Name
            transporterpayload TYPE string,   " Transporter JSON string (for Type = B)
            payload            TYPE string,
          END OF ty_payload.

    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS: update_ewbvhc
      IMPORTING
        is_header  TYPE zstr_authheader
        is_payload TYPE ty_payload
      EXPORTING
        ev_success TYPE string
        ev_error   TYPE string.

    METHODS: update_transporter
      IMPORTING
        is_header  TYPE zstr_authheader
        is_payload TYPE ty_payload
      EXPORTING
        ev_success TYPE string
        ev_error   TYPE string.
ENDCLASS.



CLASS zcl_update_ewaybill IMPLEMENTATION.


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
        AND ls_payload-plantgstin <> '27AAGCR7050Q1ZQ'
        AND ls_payload-fortype = 'IRN'.

      lv_gstin = '27AAGCR7050Q1ZQ'.

    ELSEIF ( sy-sysid = 'HM0' OR sy-sysid = 'I2G' )
        AND ls_payload-fortype = 'EWB'.

      lv_gstin = '27AACCK4472B1ZS'.

    ELSE.

      lv_gstin = ls_payload-plantgstin.

    ENDIF.

    IF sy-sysid = 'HM0' OR sy-sysid = 'I2G'.

      CLEAR: lv_url, lv_auth_url, lv_action.
      lv_url      = 'https://qa.gsthero.com/ewb/enc/v1.03/ewayapi'.
      lv_auth_url = 'https://qa.gsthero.com/ewb/enc/v1.03/authentication'.
      lv_action   = 'VEHEWB'.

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

    DATA: lv_success     TYPE string,
          lv_error       TYPE string,
          lv_success_trn TYPE string,
          lv_error_trn   TYPE string,
          lv_success_vhc TYPE string,
          lv_error_vhc   TYPE string.

    " Routing based on Type (V = Vehicle, T = Transporter, B = Both)
    CASE ls_payload-type.
      WHEN 'V'.
        " 1. Vehicle Update Only
        DATA(ls_header_vhc) = ls_header.
        ls_header_vhc-action = 'VEHEWB'.

        update_ewbvhc(
            EXPORTING
                is_header  = ls_header_vhc
                is_payload = ls_payload
            IMPORTING
                ev_success = lv_success
                ev_error   = lv_error
        ).

      WHEN 'T'.
        " 2. Transporter Update Only
        DATA(ls_header_trn) = ls_header.
        ls_header_trn-action = 'UPDATETRANSPORTER'.

        update_transporter(
            EXPORTING
                is_header  = ls_header_trn
                is_payload = ls_payload
            IMPORTING
                ev_success = lv_success
                ev_error   = lv_error
        ).

      WHEN 'B'.
        " 3. Both: Transporter update first, then Vehicle update
        DATA(ls_header_both_trn) = ls_header.
        ls_header_both_trn-action = 'UPDATETRANSPORTER'.

        update_transporter(
            EXPORTING
                is_header  = ls_header_both_trn
                is_payload = ls_payload
            IMPORTING
                ev_success = lv_success_trn
                ev_error   = lv_error_trn
        ).

        DATA(ls_header_both_vhc) = ls_header.
        ls_header_both_vhc-action = 'VEHEWB'.

        update_ewbvhc(
            EXPORTING
                is_header  = ls_header_both_vhc
                is_payload = ls_payload
            IMPORTING
                ev_success = lv_success_vhc
                ev_error   = lv_error_vhc
        ).

        IF lv_success_trn IS NOT INITIAL AND lv_success_vhc IS NOT INITIAL.
          lv_success = |\{"status":"1","message":"Transporter and Vehicle updated successfully","transporter":{ lv_success_trn },"vehicle":{ lv_success_vhc }\}|.
        ELSEIF lv_success_trn IS INITIAL AND lv_success_vhc IS NOT INITIAL.
          lv_error = |\{"status":"0","message":"Vehicle updated, but Transporter update failed","transporter_error":{ lv_error_trn },"vehicle":{ lv_success_vhc }\}|.
        ELSEIF lv_success_trn IS NOT INITIAL AND lv_success_vhc IS INITIAL.
          lv_error = |\{"status":"0","message":"Transporter updated, but Vehicle update failed","transporter":{ lv_success_trn },"vehicle_error":{ lv_error_vhc }\}|.
        ELSE.
          lv_error = |\{"status":"0","message":"Both Transporter and Vehicle update failed","transporter_error":{ lv_error_trn },"vehicle_error":{ lv_error_vhc }\}|.
        ENDIF.

      WHEN OTHERS.
        " Default / Fallback: Vehicle update
        update_ewbvhc(
            EXPORTING
                is_header  = ls_header
                is_payload = ls_payload
            IMPORTING
                ev_success = lv_success
                ev_error   = lv_error
        ).
    ENDCASE.

    IF lv_success IS INITIAL.
      response->set_status( i_code = 500 ).
      response->set_text( lv_error ).
    ELSE.
      response->set_status( i_code = 201 ).
      response->set_text( lv_success ).
    ENDIF.

  ENDMETHOD.


  METHOD update_transporter.

    TYPES: BEGIN OF ty_tr_data,
             ewaybillno      TYPE string,
             transporterid   TYPE string,
             transupdatedate TYPE string,
           END OF ty_tr_data,

           BEGIN OF ty_error,
             errorcodes TYPE string,
             errordesc  TYPE string,
           END OF ty_error,

           ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,

           BEGIN OF ty_updatetrans_res,
             data   TYPE ty_tr_data,
             status TYPE string,
             error  TYPE ty_t_error,
           END OF ty_updatetrans_res,

           BEGIN OF ty_tr_pld_data,
             ewbno         TYPE string,
             transporterid TYPE string,
           END OF ty_tr_pld_data,

           BEGIN OF ty_updt_trans_payload,
             action TYPE string,
             data   TYPE ty_tr_pld_data,
           END OF ty_updt_trans_payload.

    DATA: ls_irn_ewaybill    TYPE zdt_irn_ewaybill,
          ls_updt_payload    TYPE ty_updt_trans_payload,
          ls_updatetrans_res TYPE ty_updatetrans_res,
          lv_transupddate    TYPE d,
          lv_transupdtime    TYPE t.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    " Use transporterpayload if present (Type = B), else payload (Type = T)
    DATA(lv_request_payload) = COND string(
      WHEN is_payload-transporterpayload IS NOT INITIAL THEN is_payload-transporterpayload
      ELSE is_payload-payload
    ).

    TRY.
        TRY.
            xco_cp_json=>data->from_string( lv_request_payload )->write_to( REF #( ls_updt_payload ) ).
          CATCH cx_root INTO DATA(lx_json_err1).
            DATA(lv_error1) = lx_json_err1->get_text( ).
        ENDTRY.

        DATA(lo_destination) = cl_http_destination_provider=>create_by_url( is_header-url ).
        DATA(lo_http_client)  = cl_web_http_client_manager=>create_by_http_destination( lo_destination ).
        DATA(lo_request)      = lo_http_client->get_http_request( ).

        lo_request->set_header_field( i_name = 'Content-Type'           i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'Accept'                 i_value = 'application/json' ).
        lo_request->set_header_field( i_name = 'action'                 i_value = 'UPDATETRANSPORTER' ).
        lo_request->set_header_field( i_name = 'gstin'                  i_value = is_header-gstin ).
        lo_request->set_header_field( i_name = 'X-Connector-Auth-Token' i_value = is_header-x_connector_token ).

        lo_request->set_authorization_bearer( is_header-bearer_token ).
        lo_request->set_content_type( 'application/json' ).
        lo_request->set_text( lv_request_payload ).

        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)   = lo_response->get_status( ).
        DATA(lv_text)     = lo_response->get_text( ).

        lo_http_client->close( ).

        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

        TRY.
            xco_cp_json=>data->from_string( lv_text )->write_to( REF #( ls_updatetrans_res ) ).
          CATCH cx_root INTO DATA(lx_json_err).
            DATA(lv_error) = lx_json_err->get_text( ).
        ENDTRY.

        " Parse transUpdateDate (format: DD/MM/YYYY HH:MM:SS AM/PM)
        IF ls_updatetrans_res-data-transupdatedate IS NOT INITIAL.
          SPLIT ls_updatetrans_res-data-transupdatedate AT space INTO
            DATA(lv_tupd_date) DATA(lv_tupd_time) DATA(lv_tampm).

          SPLIT lv_tupd_date AT '/' INTO DATA(lv_tdd) DATA(lv_tmm) DATA(lv_tyyyy).
          SPLIT lv_tupd_time AT ':' INTO DATA(lv_thh) DATA(lv_tmin) DATA(lv_tss).

          IF lv_tampm IS NOT INITIAL.
            IF lv_tampm = 'PM' AND lv_thh <> '12'.
              lv_thh = |{ lv_thh + 12 }|.
            ELSEIF lv_tampm = 'AM' AND lv_thh = '12'.
              lv_thh = '00'.
            ENDIF.
          ENDIF.

          lv_transupddate = |{ lv_tyyyy }{ lv_tmm }{ lv_tdd }|.
          lv_transupdtime = |{ lv_thh }{ lv_tmin }{ lv_tss }|.
        ENDIF.

        " Save into database table zdt_irn_ewaybill
        IF ls_updatetrans_res IS NOT INITIAL.
          CLEAR ls_irn_ewaybill.
          ls_irn_ewaybill = VALUE #(
                client             = sy-mandt
                inv_uuid           = lv_uuid
                actionname         = 'UPDATETRANSPORTER'
                irn                = is_payload-irn
                status             = COND char1(
                                         WHEN ls_updatetrans_res-status = '1'
                                           THEN 'S'
                                           ELSE 'E' )
                ewaybillno         = ls_updt_payload-data-ewbno
                invoice            = |{ is_payload-billingdocument ALPHA = IN }|
                postingdate        = lv_transupddate
                postingtime        = lv_transupdtime
                transportergstin   = COND #( WHEN is_payload-transportergstin IS NOT INITIAL
                                             THEN is_payload-transportergstin
                                             ELSE ls_updt_payload-data-transporterid )
                transporter        = is_payload-transporter
                actiondescription  = 'Update Transporter Details'
                requestjson        = lv_request_payload
                responsejson       = lv_text
                createdat          = lv_timestamp
                createdby          = lv_user
                lastchangedat      = lv_timestamp
                lastchangedby      = lv_user
                locallastchangedat = lv_timestamp
          ).

          INSERT zdt_irn_ewaybill FROM @ls_irn_ewaybill.
        ENDIF.

        IF ls_updatetrans_res-status = '1'.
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


  METHOD update_ewbvhc.

    TYPES: BEGIN OF ty_data,
             vehupddate TYPE string,
             validupto  TYPE string,
           END OF ty_data,

           BEGIN OF ty_error,
             errorcodes TYPE string,
             errordesc  TYPE string,
           END OF ty_error,

           ty_t_error TYPE STANDARD TABLE OF ty_error WITH EMPTY KEY,

           BEGIN OF ty_updateewb_res,
             data   TYPE ty_data,
             status TYPE string,
             error  TYPE ty_t_error,
           END OF ty_updateewb_res,

           BEGIN OF ty_pl_data,
             ewbno        TYPE string,
             transmode    TYPE string,
             vehicleno    TYPE string,
             vehicletype  TYPE string,
             fromplace    TYPE string,
             fromstate    TYPE string,
             reasoncode   TYPE string,
             reasonrem    TYPE string,
             transdocno   TYPE string,
             transdocdate TYPE string,
           END OF ty_pl_data,

           BEGIN OF ty_updt_payload,
             action TYPE string,
             data   TYPE ty_pl_data,
           END OF ty_updt_payload.

    DATA: ls_irn_ewaybill  TYPE zdt_irn_ewaybill,
          ls_updt_payload  TYPE ty_updt_payload,
          ls_updateewb_res TYPE ty_updateewb_res,
          lv_vehupddate    TYPE d,
          lv_vehupdtime    TYPE t,
          lv_validuptodate TYPE d,
          lv_validuptotime TYPE t,
          lv_transportdate TYPE d.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user) = cl_abap_context_info=>get_user_technical_name( ).

    TRY.

        TRY.
            xco_cp_json=>data->from_string( is_payload-payload )->write_to( REF #( ls_updt_payload ) ).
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
            xco_cp_json=>data->from_string( lv_text )->write_to( REF #( ls_updateewb_res ) ).
          CATCH cx_root INTO DATA(lx_json_err).
            DATA(lv_error) = lx_json_err->get_text( ).
        ENDTRY.

        IF ls_updateewb_res-data-vehupddate IS NOT INITIAL.

          SPLIT ls_updateewb_res-data-vehupddate AT space INTO
          DATA(lv_vupd_date) DATA(lv_vupd_time) DATA(lv_vampm).

          SPLIT lv_vupd_date AT '/'
          INTO DATA(lv_vdd) DATA(lv_vmm) DATA(lv_vyyyy).

          SPLIT lv_vupd_time AT ':' INTO DATA(lv_vhh) DATA(lv_vmin) DATA(lv_vss).

          IF lv_vampm IS NOT INITIAL.
            IF lv_vampm = 'PM' AND lv_vhh <> '12'.
              lv_vhh = |{ lv_vhh + 12 }|.
            ELSEIF lv_vampm = 'AM' AND lv_vhh = '12'.
              lv_vhh = '00'.
            ENDIF.
          ENDIF.

          lv_vehupddate = |{ lv_vyyyy }{ lv_vmm }{ lv_vdd }|.
          lv_vehupdtime = |{ lv_vhh }{ lv_vmin }{ lv_vss }|.

        ENDIF.


        IF ls_updateewb_res-data-validupto IS NOT INITIAL.

          SPLIT ls_updateewb_res-data-validupto AT space INTO
          DATA(lv_vu_date) DATA(lv_vu_time) DATA(lv_vu_ampm).

          SPLIT lv_vu_date AT '/'
          INTO DATA(lv_vu_dd) DATA(lv_vu_mm) DATA(lv_vu_yyyy).

          SPLIT lv_vu_time AT ':' INTO DATA(lv_vu_hh) DATA(lv_vu_min) DATA(lv_vu_ss).

          IF lv_vu_ampm IS NOT INITIAL.
            IF lv_vu_ampm = 'PM' AND lv_vu_hh <> '12'.
              lv_vu_hh = |{ lv_vu_hh + 12 }|.
            ELSEIF lv_vu_ampm = 'AM' AND lv_vu_hh = '12'.
              lv_vu_hh = '00'.
            ENDIF.
          ENDIF.

          lv_validuptodate = |{ lv_vu_yyyy }{ lv_vu_mm }{ lv_vu_dd }|.
          lv_validuptotime = |{ lv_vu_hh }{ lv_vu_min }{ lv_vu_ss }|.

        ENDIF.

        IF ls_updateewb_res IS NOT INITIAL.
          CLEAR ls_irn_ewaybill.
          IF ls_updt_payload-data-transdocdate IS NOT INITIAL.
            SPLIT ls_updt_payload-data-transdocdate AT '/' INTO DATA(lv_dd) DATA(lv_mm) DATA(lv_yyyy).
            DATA(lv_trn_date) = |{ lv_yyyy }{ lv_mm }{ lv_dd }|.
            lv_transportdate = lv_trn_date.
          ENDIF.
          ls_irn_ewaybill = VALUE #(
                client                  = sy-mandt
                inv_uuid                = lv_uuid
                actionname              = is_header-action
                irn                     = is_payload-irn
                status                  = COND char1(
                                              WHEN ls_updateewb_res-status = '1'
                                                THEN 'S'
                                                ELSE 'E' )
                ewaybillno              = ls_updt_payload-data-ewbno
                invoice                 = |{ is_payload-billingdocument ALPHA = IN }|
                postingdate             = lv_vehupddate
                postingtime             = lv_vehupdtime
                ewaybillvalidtilldate   = lv_validuptodate
                ewaybillvalidtilltime   = lv_validuptotime
                cancelcode              = ls_updt_payload-data-reasoncode
                cancelremark            = ls_updt_payload-data-reasonrem
                transportdocumentnumber = ls_updt_payload-data-transdocno
                transportdocumentdate   = lv_transportdate
                modeoftransport         = ls_updt_payload-data-transmode
                vehicletype             = ls_updt_payload-data-vehicletype
                vehiclenumber           = ls_updt_payload-data-vehicleno
                transportergstin        = is_payload-transportergstin
                transporter             = is_payload-transporter
                actiondescription       = 'Update Vehicle Details'
                requestjson             = is_payload-payload
                responsejson            = lv_text
                createdat               = lv_timestamp
                createdby               = lv_user
                lastchangedat           = lv_timestamp
                lastchangedby           = lv_user
                locallastchangedat      = lv_timestamp
          ).

          INSERT zdt_irn_ewaybill FROM @ls_irn_ewaybill.

        ENDIF.

        IF ls_updateewb_res-status = '1'.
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

