CLASS zcl_testing DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.



CLASS ZCL_TESTING IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    TRY.
        " 1. Must use /scs_ext/ (external path)
*        DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).
        DATA(lv_uuid_x)  = cl_system_uuid=>create_uuid_x16_static( ).
        DATA(lv_uuid_hex) = to_lower( |{ lv_uuid_x }| ).   " 32 hex chars, no dashes

        DATA lv_uuid TYPE string.
        lv_uuid = |{ lv_uuid_hex+0(8) }-{ lv_uuid_hex+8(4) }-{ lv_uuid_hex+12(4) }-{ lv_uuid_hex+16(4) }-{ lv_uuid_hex+20(12) }|.
                DATA lv_message_id TYPE string VALUE 'MSG_1787648564549'.
        DATA lv_url TYPE string.

        lv_url = |https://my440326-api.s4hana.cloud.sap/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques?MessageId={ lv_uuid }|.


        DATA(lo_dest) = cl_http_destination_provider=>create_by_url( i_url = lv_url ).
        DATA(lo_http_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
        DATA(lo_request)     = lo_http_client->get_http_request( ).

        " 2. Basic Authentication
        lo_request->set_authorization_basic(
          i_username = 'YASH_DEV'
          i_password = 'QcoHQzH(fu7V%>y7pkrUoL[$tcc>Sd%xJEF2F<iW' ).

        " 3. Header fields
        lo_request->set_header_fields( VALUE #(
          ( name = 'Content-Type' value = 'text/xml; charset=UTF-8' )
          ( name = 'SOAPAction'   value = 'http://sap.com/xi/SAPSCORE/SFIN/JournalEntryBulkClearingRequest_In/JournalEntryBulkClearingRequest_InRequest' )
        ) ).

        " 4. Build XML payload as a STRING
        DATA lv_xml_payload TYPE string.
*        lv_xml_payload =
*          |<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:sfin="http://sap.com/xi/SAPSCORE/SFIN">| &
*          |  <soapenv:Header xmlns:wsa="http://www.w3.org/2005/08/addressing">| &
*          |    <wsa:Action soapenv:mustUnderstand="1">http://sap.com/xi/SAPSCORE/SFIN/JournalEntryBulkClearingRequest_In/JournalEntryBulkClearingRequest_InRequest</wsa:Action>| &
*          |    <wsa:MessageID soapenv:mustUnderstand="1">uuid:{ lv_uuid }</wsa:MessageID>| &
*          |  </soapenv:Header>| &
*          |  <soapenv:Body>| &
*          |    <sfin:JournalEntryBulkClearingRequest>| &
*          |      <MessageHeader>| &
*          |        <ID>MSG_1787648564549</ID>| &
*          |        <CreationDateTime>2026-08-25T09:02:44.549Z</CreationDateTime>| &
*          |        <TestDataIndicator>false</TestDataIndicator>| &
*          |      </MessageHeader>| &
*          |      <JournalEntryClearingRequest>| &
*          |        <MessageHeader>| &
*          |          <ID>SUB_MSG_1787648564549</ID>| &
*          |          <CreationDateTime>2026-08-25T09:02:44.549Z</CreationDateTime>| &
*          |        </MessageHeader>| &
*          |        <JournalEntry>| &
*          |          <CompanyCode>1000</CompanyCode>| &
*          |          <AccountingDocumentType>AB</AccountingDocumentType>| &
*          |          <DocumentDate>2026-08-26</DocumentDate>| &
*          |          <PostingDate>2026-08-26</PostingDate>| &
*          |          <CurrencyCode>INR</CurrencyCode>| &
*          |          <DocumentHeaderText>Customer Payment Clearing</DocumentHeaderText>| &
*          |          <CreatedByUser>API</CreatedByUser>| &
*          |          <APARItems>| &
*          |            <ReferenceDocumentItem>1</ReferenceDocumentItem>| &
*          |            <CompanyCode>1000</CompanyCode>| &
*          |            <AccountType>D</AccountType>| &
*          |            <APARAccount>0001000013</APARAccount>| &
*          |            <FiscalYear>2026</FiscalYear>| &
*          |            <AccountingDocument>1400000330</AccountingDocument>| &
*          |            <AccountingDocumentItem>000003</AccountingDocumentItem>| &
*          |          </APARItems>| &
*          |          <APARItems>| &
*          |            <ReferenceDocumentItem>2</ReferenceDocumentItem>| &
*          |            <CompanyCode>1000</CompanyCode>| &
*          |            <AccountType>D</AccountType>| &
*          |            <APARAccount>0001000013</APARAccount>| &
*          |            <FiscalYear>2026</FiscalYear>| &
*          |            <AccountingDocument>9400000020</AccountingDocument>| &
*          |            <AccountingDocumentItem>000001</AccountingDocumentItem>| &
*          |          </APARItems>| &
*          |          <APARItems>| &
*          |            <ReferenceDocumentItem>3</ReferenceDocumentItem>| &
*          |            <CompanyCode>1000</CompanyCode>| &
*          |            <AccountType>D</AccountType>| &
*          |            <APARAccount>0001000013</APARAccount>| &
*          |            <FiscalYear>2026</FiscalYear>| &
*          |            <AccountingDocument>9400000021</AccountingDocument>| &
*          |            <AccountingDocumentItem>000001</AccountingDocumentItem>| &
*          |          </APARItems>| &
*          |        </JournalEntry>| &
*          |      </JournalEntryClearingRequest>| &
*          |    </sfin:JournalEntryBulkClearingRequest>| &
*          |  </soapenv:Body>| &
*          |</soapenv:Envelope>|.

lv_xml_payload =
          |<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:sfin="http://sap.com/xi/SAPSCORE/SFIN">| &
          |  <soapenv:Header xmlns:wsa="http://www.w3.org/2005/08/addressing">| &
          |    <wsa:To>https://my440326-api.s4hana.cloud.sap/sap/bc/srt/scs_ext/sap/journalentrybulkclearingreques</wsa:To>| &
          |    <wsa:Action soapenv:mustUnderstand="1">http://sap.com/xi/SAPSCORE/SFIN/JournalEntryBulkClearingRequest_In/JournalEntryBulkClearingRequest_InRequest</wsa:Action>| &
          |    <wsa:MessageID soapenv:mustUnderstand="1">uuid:{ lv_uuid }</wsa:MessageID>| &
          |  </soapenv:Header>| &
          |  <soapenv:Body>| &
          |    <sfin:JournalEntryBulkClearingRequest>| &
          |      <MessageHeader>| &
          |        <ID>MSG_1787648564549</ID>| &
          |        <CreationDateTime>2026-08-25T09:02:44.549Z</CreationDateTime>| &
          |        <TestDataIndicator>false</TestDataIndicator>| &
          |      </MessageHeader>| &
          |      <JournalEntryClearingRequest>| &
          |        <MessageHeader>| &
          |          <ID>SUB_MSG_1787648564549</ID>| &
          |          <CreationDateTime>2026-08-25T09:02:44.549Z</CreationDateTime>| &
          |        </MessageHeader>| &
          |        <JournalEntry>| &
          |          <CompanyCode>1000</CompanyCode>| &
          |          <AccountingDocumentType>DZ</AccountingDocumentType>| &
          |          <DocumentDate>2026-08-26</DocumentDate>| &
          |          <PostingDate>2026-08-26</PostingDate>| &
          |          <CurrencyCode>INR</CurrencyCode>| &
          |          <DocumentHeaderText>Customer Payment Clearing</DocumentHeaderText>| &
          |          <CreatedByUser>API</CreatedByUser>| &
          |          <APARItems>| &
          |            <ReferenceDocumentItem>1</ReferenceDocumentItem>| &
          |            <CompanyCode>1000</CompanyCode>| &
          |            <AccountType>D</AccountType>| &
          |            <APARAccount>0001000020</APARAccount>| &
          |            <FiscalYear>2026</FiscalYear>| &
          |            <AccountingDocument>1400000339</AccountingDocument>| &
          |            <AccountingDocumentItem>000003</AccountingDocumentItem>| &
          |          </APARItems>| &
          |          <APARItems>| &
          |            <ReferenceDocumentItem>2</ReferenceDocumentItem>| &
          |            <CompanyCode>1000</CompanyCode>| &
          |            <AccountType>D</AccountType>| &
          |            <APARAccount>0001000020</APARAccount>| &
          |            <FiscalYear>2026</FiscalYear>| &
          |            <AccountingDocument>9400000172</AccountingDocument>| &
          |            <AccountingDocumentItem>000001</AccountingDocumentItem>| &
          |          </APARItems>| &
          |          <APARItems>| &
          |            <ReferenceDocumentItem>3</ReferenceDocumentItem>| &
          |            <CompanyCode>1000</CompanyCode>| &
          |            <AccountType>D</AccountType>| &
          |            <APARAccount>0001000020</APARAccount>| &
          |            <FiscalYear>2026</FiscalYear>| &
          |            <AccountingDocument>9400000173</AccountingDocument>| &
          |            <AccountingDocumentItem>000001</AccountingDocumentItem>| &
          |          </APARItems>| &
          |        </JournalEntry>| &
          |      </JournalEntryClearingRequest>| &
          |    </sfin:JournalEntryBulkClearingRequest>| &
          |  </soapenv:Body>| &
          |</soapenv:Envelope>|.

        lo_request->set_text( lv_xml_payload ).

        " 5. Execute POST
        DATA(lo_response) = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)   = lo_response->get_status( ).

        out->write( |HTTP Status: { ls_status-code }| ).
        out->write( |Reason: { ls_status-reason }| ).
        out->write( lo_response->get_text( ) ).

      CATCH cx_root INTO DATA(lx_err).
        out->write( lx_err->get_text( ) ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
