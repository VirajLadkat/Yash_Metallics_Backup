*CLASS ZCL_HS_JOURNALENTRYCLEARING DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension.
*
*ENDCLASS.
*
*
*CLASS ZCL_HS_JOURNALENTRYCLEARING IMPLEMENTATION.
*
*  METHOD if_http_service_extension~handle_request.
*
*    TRY.
*
*        DATA(lv_xml_payload) = request->get_text( ).
*
*        IF lv_xml_payload IS INITIAL.
*
*          response->set_text(
*            `ERROR: XML payload is empty`
*          ).
*
*          RETURN.
*
*        ENDIF.
*
*        DATA(lv_uuid_x) =
*          cl_system_uuid=>create_uuid_x16_static( ).
*
*        DATA(lv_uuid_hex) =
*          to_lower( |{ lv_uuid_x }| ).
*
*        DATA(lv_uuid) =
*          |{ lv_uuid_hex+0(8) }-{ lv_uuid_hex+8(4) }-{ lv_uuid_hex+12(4) }-{ lv_uuid_hex+16(4) }-{ lv_uuid_hex+20(12) }|.
*
*        DATA(lv_url) =
*          |https://my440326-api.s4hana.cloud.sap/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques?MessageId={ lv_uuid }|.
*
*        DATA(lo_dest) =
*          cl_http_destination_provider=>create_by_url(
*            i_url = lv_url
*          ).
*
*        DATA(lo_http_client) =
*          cl_web_http_client_manager=>create_by_http_destination(
*            lo_dest
*          ).
*
*        DATA(lo_request) =
*          lo_http_client->get_http_request( ).
*
*        lo_request->set_authorization_basic(
*          i_username = 'YASH_DEV'
*          i_password = 'QcoHQzH(fu7V%>y7pkrUoL[$tcc>Sd%xJEF2F<iW'
*        ).
*
*        lo_request->set_header_fields(
*          VALUE #(
*            (
*              name  = 'Content-Type'
*              value = 'text/xml; charset=UTF-8'
*            )
*            (
*              name  = 'SOAPAction'
*              value = 'http://sap.com/xi/SAPSCORE/SFIN/JournalEntryBulkClearingRequest_In/JournalEntryBulkClearingRequest_InRequest'
*            )
*          )
*        ).
*
*        lo_request->set_text(
*          lv_xml_payload
*        ).
*
*        DATA(lo_response) =
*          lo_http_client->execute(
*            if_web_http_client=>post
*          ).
*
*        DATA(ls_status) =
*          lo_response->get_status( ).
*
*        DATA(lv_response_text) =
*          lo_response->get_text( ).
*
*        response->set_text(
*          |HTTP Status: { ls_status-code }\n| &&
*          |Reason: { ls_status-reason }\n| &&
*          |{ lv_response_text }|
*        ).
*
*      CATCH cx_root INTO DATA(lx_error).
*
*        response->set_text(
*          |ERROR: { lx_error->get_text( ) }|
*        ).
*
*    ENDTRY.
*
*  ENDMETHOD.
*
*ENDCLASS.


*
*CLASS zcl_hs_journalentryclearing DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*    INTERFACES if_http_service_extension.
*
*ENDCLASS.
*
*
*
*CLASS zcl_hs_journalentryclearing IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*    DATA: lv_username TYPE string,
*          lv_password TYPE string.
*    TRY.
*        DATA(lv_incoming_payload) = request->get_text( ).
*
*        IF lv_incoming_payload IS INITIAL.
*          response->set_text( `ERROR: XML payload is empty` ).
*          RETURN.
*        ENDIF.
*
*        " 1. Generate ONE fresh UUID for this outbound call
*        DATA(lv_uuid_x)   = cl_system_uuid=>create_uuid_x16_static( ).
*        DATA(lv_uuid_hex) = to_lower( |{ lv_uuid_x }| ).
*        DATA(lv_uuid)     = |{ lv_uuid_hex+0(8) }-{ lv_uuid_hex+8(4) }-{ lv_uuid_hex+12(4) }-{ lv_uuid_hex+16(4) }-{ lv_uuid_hex+20(12) }|.
*
*        " 2. Force the OUTBOUND payload's wsa:MessageID to match this fresh UUID,
*        "    regardless of whatever ID the client embedded
*        DATA(lv_xml_payload) = lv_incoming_payload.
*
*        REPLACE REGEX '<wsa:MessageID[^>]*>uuid:[0-9a-fA-F-]+</wsa:MessageID>'
*          IN lv_xml_payload
*          WITH |<wsa:MessageID soapenv:mustUnderstand="1">uuid:{ lv_uuid }</wsa:MessageID>|.
*
*        " 3. Build outbound URL using the SAME uuid — now guaranteed consistent
**        IF sy-sysid = 'HM0'.
**          DATA(lv_url) = |https://my440326-api.s4hana.cloud.sap/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques?MessageId={ lv_uuid }|.
**          lv_username = 'YASH_DEV'.
**          lv_password = 'QcoHQzH(fu7V%>y7pkrUoL[$tcc>Sd%xJEF2F<iW'.
**        ENDIF.
*
*        IF sy-sysid = 'HM0'.
*
*          " DEV system
*          DATA(lv_url) =
*            |https://my440326-api.s4hana.cloud.sap/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques?MessageId={ lv_uuid }|.
*
*          lv_username = 'YASH_DEV'.
*          lv_password = 'QcoHQzH(fu7V%>y7pkrUoL[$tcc>Sd%xJEF2F<iW'.
*
*        ELSEIF sy-sysid = 'QAS'.
*
*          " QAS system
*          lv_url =
*            |https://my441677.s4hana.cloud.sap/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques?MessageId={ lv_uuid }|.
*
*          lv_username = 'YASH_QAS_RAP'.
*          lv_password = 'p#AfN{HZvj9whZUtJ+{aom6a>uHBb&to%Ny{s~kd'.
*
*        ELSE.
*
*          response->set_text(
*            |ERROR: Unsupported system ID: { sy-sysid }|
*          ).
*          RETURN.
*
*        ENDIF.
*
*
*        DATA(lo_dest)        = cl_http_destination_provider=>create_by_url( i_url = lv_url ).
*        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
*        DATA(lo_request)     = lo_http_client->get_http_request( ).
*
*        lo_request->set_authorization_basic(
*          i_username = lv_username
*          i_password = lv_password ).
*
*        lo_request->set_header_fields( VALUE #(
*          ( name = 'Content-Type' value = 'text/xml; charset=UTF-8' )
*          ( name = 'SOAPAction'   value = 'http://sap.com/xi/SAPSCORE/SFIN/JournalEntryBulkClearingRequest_In/JournalEntryBulkClearingRequest_InRequest' )
*        ) ).
*
*        lo_request->set_text( lv_xml_payload ).
*
*        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).
*        DATA(ls_status)   = lo_response->get_status( ).
*        DATA(lv_response_text) = lo_response->get_text( ).
*        lo_http_client->close( ).
*        response->set_text(
*          |HTTP Status: { ls_status-code }\n| &&
*          |Reason: { ls_status-reason }\n| &&
*          |{ lv_response_text }| ).
*
*      CATCH cx_root INTO DATA(lx_error).
*        response->set_text( |ERROR: { lx_error->get_text( ) }| ).
*    ENDTRY.
*
*  ENDMETHOD.
*ENDCLASS.


CLASS zcl_hs_journalentryclearing DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

ENDCLASS.



CLASS ZCL_HS_JOURNALENTRYCLEARING IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    TRY.
        DATA(lv_incoming_payload) = request->get_text( ).

        IF lv_incoming_payload IS INITIAL.
          response->set_text( `ERROR: XML payload is empty` ).
          RETURN.
        ENDIF.

        " 1. Generate ONE fresh UUID for this outbound call
        DATA(lv_uuid_x)   = cl_system_uuid=>create_uuid_x16_static( ).
        DATA(lv_uuid_hex) = to_lower( |{ lv_uuid_x }| ).
        DATA(lv_uuid)     = |{ lv_uuid_hex+0(8) }-{ lv_uuid_hex+8(4) }-{ lv_uuid_hex+12(4) }-{ lv_uuid_hex+16(4) }-{ lv_uuid_hex+20(12) }|.

        " 2. Force the OUTBOUND payload's wsa:MessageID to match this fresh UUID
        DATA(lv_xml_payload) = lv_incoming_payload.

        REPLACE REGEX '<wsa:MessageID[^>]*>uuid:[0-9a-fA-F-]+</wsa:MessageID>'
          IN lv_xml_payload
          WITH |<wsa:MessageID soapenv:mustUnderstand="1">uuid:{ lv_uuid }</wsa:MessageID>|.

        " 3. Identify the current tenant (e.g. my440326) from the system URL
        DATA(lv_system_url) = to_lower( cl_abap_context_info=>get_system_url( ) ).
        REPLACE FIRST OCCURRENCE OF 'https://' IN lv_system_url WITH ''.

        DATA(lv_tenant) = substring_before( val = lv_system_url sub = '.' ).
        REPLACE FIRST OCCURRENCE OF '-api' IN lv_tenant WITH ''.

        IF lv_tenant IS INITIAL.
          response->set_text( |ERROR: Could not determine current system URL| ).
          RETURN.
        ENDIF.

        " 4. Read tenant URL + communication user + password from custom table
        DATA(lv_pattern) = |%{ lv_tenant }%|.

        SELECT SINGLE tenanturl, commuser, password
          FROM zdt_commuser
          WHERE tenanturl LIKE @lv_pattern
          INTO @DATA(ls_comm).

        IF sy-subrc <> 0.
          response->set_text(
            |ERROR: No entry found in ZDT_COMMUSER for tenant { lv_tenant }| ).
          RETURN.
        ENDIF.

        " 5. Build outbound URL using the SAME uuid
        DATA(lv_base_url) = ls_comm-tenanturl.
        IF lv_base_url CP '*/'.
          lv_base_url = substring( val = lv_base_url len = strlen( lv_base_url ) - 1 ).
        ENDIF.

        DATA(lv_url) =
          |{ lv_base_url }/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques?MessageId={ lv_uuid }|.

        DATA(lo_dest)        = cl_http_destination_provider=>create_by_url( i_url = lv_url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        lo_request->set_authorization_basic(
          i_username = CONV string( ls_comm-commuser )
          i_password = CONV string( ls_comm-password ) ).

        lo_request->set_header_fields( VALUE #(
          ( name = 'Content-Type' value = 'text/xml; charset=UTF-8' )
          ( name = 'SOAPAction'   value = 'http://sap.com/xi/SAPSCORE/SFIN/JournalEntryBulkClearingRequest_In/JournalEntryBulkClearingRequest_InRequest' )
        ) ).

        lo_request->set_text( lv_xml_payload ).

        DATA(lo_response)      = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)        = lo_response->get_status( ).
        DATA(lv_response_text) = lo_response->get_text( ).
        lo_http_client->close( ).

        response->set_text(
          |HTTP Status: { ls_status-code }\n| &&
          |Reason: { ls_status-reason }\n| &&
          |{ lv_response_text }| ).

      CATCH cx_root INTO DATA(lx_error).
        response->set_text( |ERROR: { lx_error->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
