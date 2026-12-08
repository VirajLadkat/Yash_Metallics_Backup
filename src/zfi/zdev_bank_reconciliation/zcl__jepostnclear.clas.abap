*CLASS zcl__jepostnclear DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension .
*
*    " 1. Currency Amount Item
*    TYPES: BEGIN OF ty_currency_amount,
*             currencyrole           TYPE string,
*             currency               TYPE string,
*             journalentryitemamount TYPE string,
*           END OF ty_currency_amount,
*
*           tt_currency_amount TYPE STANDARD TABLE OF ty_currency_amount WITH EMPTY KEY.
*
*    " 2. G/L Account Line Item
*    TYPES: BEGIN OF ty_gl_item,
*             glaccountlineitem   TYPE string,
*             glaccount           TYPE string,
*             housebank           TYPE string,
*             housebankaccount    TYPE string,
*             costcenter          TYPE string,
*             businessplace       TYPE string,
*             assignmentreference TYPE string,
*             _currencyamount     TYPE tt_currency_amount,
*           END OF ty_gl_item,
*           tt_gl_items TYPE STANDARD TABLE OF ty_gl_item WITH EMPTY KEY.
*
*    " 3. Top-Level Journal Entry Header (The Payload)
*    TYPES: BEGIN OF ty_journal_entry_payload,
*             companycode                  TYPE string,
*             businesstransactiontype      TYPE string,
*             accountingdocumenttype       TYPE string,
*             documentreferenceid          TYPE string,
*             createdbyuser                TYPE string,
*             documentdate                 TYPE string,
*             postingdate                  TYPE string,
*             taxdeterminationdate         TYPE string,
*             accountingdocumentheadertext TYPE string,
*             _glitems                     TYPE tt_gl_items,
*           END OF ty_journal_entry_payload.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS zcl__jepostnclear IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA: ls_payload   TYPE ty_journal_entry_payload,
*          lv_error_msg TYPE string,
*          lv_msg_text  TYPE string.
*
*    response->set_header_field(
*        i_name  = 'Access-Control-Allow-Origin'
*        i_value = '*'
*      ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Credentials'
*      i_value = 'true'
*    ).
*
*    TRY.
*
*        DATA(lv_payload) = request->get_text( ).
*
*        xco_cp_json=>data->from_string(
*          lv_payload
*        )->write_to(
*          REF #( ls_payload )
*        ).
*
*        DATA:
*          lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post,
*          lv_cid     TYPE abp_behv_cid.
*
*        TRY.
*
*            lv_cid =
*              to_upper(
*                cl_uuid_factory=>create_system_uuid(
*                )->create_uuid_x16( )
*              ).
*
*          CATCH cx_uuid_error INTO DATA(lx_uuid).
*
*            response->set_status( i_code = 500 ).
*            response->set_text( lx_uuid->get_text( ) ).
*            RETURN.
*
*        ENDTRY.
*
*        APPEND INITIAL LINE TO lt_je_deep
*            ASSIGNING FIELD-SYMBOL(<je_deep>).
*
**        DATA: lt_glitems LIKE <je_deep>-%param-_glitems,
**              ls_glitem  LIKE LINE OF lt_glitems.
*
*        <je_deep>-%cid                                  = lv_cid.
*        <je_deep>-%param-companycode                    = ls_payload-companycode.
*        <je_deep>-%param-businesstransactiontype        = ls_payload-businesstransactiontype.
*        <je_deep>-%param-accountingdocumenttype         = ls_payload-accountingdocumenttype.
*        <je_deep>-%param-documentreferenceid            = ls_payload-documentreferenceid.
*        <je_deep>-%param-createdbyuser                  = cl_abap_context_info=>get_user_technical_name( ).
*        <je_deep>-%param-documentdate                   = ls_payload-documentdate.
*        <je_deep>-%param-postingdate                    = ls_payload-postingdate.
*        <je_deep>-%param-taxdeterminationdate           = ls_payload-taxdeterminationdate.
*        <je_deep>-%param-accountingdocumentheadertext   = ls_payload-accountingdocumentheadertext.
*
**        LOOP AT ls_payload-_glitems INTO DATA(ls_glitem_pl).
**          ls_glitem-glaccountlineitem           = ls_glitem_pl-glaccountlineitem.
**          ls_glitem-glaccount                   = ls_glitem_pl-glaccount.
**          ls_glitem-housebank                   = ls_glitem_pl-housebank.
**          ls_glitem-housebankaccount            = ls_glitem_pl-housebankaccount.
**          ls_glitem-businessplace               = ls_glitem_pl-businessplace.
**          ls_glitem-assignmentreference         = ls_glitem_pl-assignmentreference.
**          LOOP AT ls_glitem_pl-_currencyamount INTO DATA(ls_curr).
**            APPEND INITIAL LINE TO ls_glitem-_currencyamount
**                ASSIGNING FIELD-SYMBOL(<ls_bank_curr>).
**            <ls_bank_curr>-currencyrole           = ls_curr-currencyrole.
**            <ls_bank_curr>-currency               = ls_curr-currency.
**            <ls_bank_curr>-journalentryitemamount = ls_curr-journalentryitemamount.
**          ENDLOOP.
**
**          APPEND ls_glitem TO lt_glitems.
**        ENDLOOP.
*
**        <je_deep>-%param-_glitems = lt_glitems.
*
*
*        <je_deep>-%param-_glitems = VALUE #(
*            FOR ls_pl IN ls_payload-_glitems
*            (
*                glaccountlineitem   = ls_pl-glaccountlineitem
*                glaccount           = ls_pl-glaccount
*                housebank           = ls_pl-housebank
*                housebankaccount    = ls_pl-housebankaccount
*                businessplace       = ls_pl-businessplace
*                costcenter          = ls_pl-costcenter
*                assignmentreference = ls_pl-assignmentreference
*                _currencyamount     = VALUE #(
*                    FOR ls_c IN ls_pl-_currencyamount
*                    (
*                        currencyrole           = ls_c-currencyrole
*                        currency               = ls_c-currency
*                        journalentryitemamount = ls_c-journalentryitemamount
*                     )
*                )
*            )
*        ).
*        TRY.
*
*            MODIFY ENTITIES OF i_journalentrytp
*              ENTITY journalentry
*              EXECUTE post FROM lt_je_deep
*              FAILED   DATA(ls_failed_deep)
*              REPORTED DATA(ls_reported_deep)
*              MAPPED   DATA(ls_mapped_deep).
*
*          CATCH cx_root INTO DATA(lx_post).
*
*            response->set_status( i_code = 500 ).
*            response->set_text( lx_post->get_longtext( ) ).
*            RETURN.
*
*        ENDTRY.
*
*        IF ls_failed_deep IS NOT INITIAL.
*
*          CLEAR lv_error_msg.
*
*          LOOP AT ls_reported_deep-journalentry
*            ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
*
*            IF <ls_reported_deep>-%msg IS BOUND.
*
*              DATA(lo_deep_msg) =
*                <ls_reported_deep>-%msg.
*
*              lv_msg_text =
*                lo_deep_msg->if_message~get_text( ).
*
*              lv_error_msg =
*                COND string(
*                  WHEN lv_error_msg IS INITIAL
*                  THEN lv_msg_text
*                  ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }|
*                ).
*
*            ENDIF.
*
*          ENDLOOP.
*
*          response->set_status( i_code = 500 ).
*
*          response->set_text(
*            COND string(
*              WHEN lv_error_msg IS NOT INITIAL
*              THEN lv_error_msg
*              ELSE 'Journal entry post request failed.'
*            )
*          ).
*
*          RETURN.
*
*        ENDIF.
*
*      CATCH cx_root INTO DATA(lx_json).
*
*        response->set_status( i_code = 400 ).
*
*        response->set_text(
*          |Invalid JSON payload: { lx_json->get_text( ) }|
*        ).
*
*        RETURN.
*
*    ENDTRY.
*  ENDMETHOD.
*ENDCLASS.

CLASS zcl__jepostnclear DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    " 1. Currency Amount Item
    TYPES: BEGIN OF ty_currency_amount,
             currencyrole           TYPE string,
             currency               TYPE string,
             journalentryitemamount TYPE string,
           END OF ty_currency_amount,

           tt_currency_amount TYPE STANDARD TABLE OF ty_currency_amount WITH EMPTY KEY.

    " 2. G/L Account Line Item
    TYPES: BEGIN OF ty_gl_item,
             glaccountlineitem   TYPE string,
             glaccount           TYPE string,
             housebank           TYPE string,
             housebankaccount    TYPE string,
             costcenter          TYPE string,
             businessplace       TYPE string,
             assignmentreference TYPE string,
             _currencyamount     TYPE tt_currency_amount,
           END OF ty_gl_item,
           tt_gl_items TYPE STANDARD TABLE OF ty_gl_item WITH EMPTY KEY.

    " 3. Top-Level Journal Entry Header (The Payload)
    TYPES: BEGIN OF ty_journal_entry_payload,
             companycode                  TYPE string,
             businesstransactiontype      TYPE string,
             accountingdocumenttype       TYPE string,
             documentreferenceid          TYPE string,
             createdbyuser                TYPE string,
             documentdate                 TYPE string,
             postingdate                  TYPE string,
             taxdeterminationdate         TYPE string,
             accountingdocumentheadertext TYPE string,
             " --- original (bank) document that must be cleared ---
             cleardocument                TYPE string,
             cleardocumentitem            TYPE string,
             clearfiscalyear              TYPE string,
             _glitems                     TYPE tt_gl_items,
           END OF ty_journal_entry_payload.

  PROTECTED SECTION.
  PRIVATE SECTION.

    METHODS to_iso_date
      IMPORTING iv_date        TYPE string
      RETURNING VALUE(rv_date) TYPE string.

    METHODS clear_items
      IMPORTING iv_company_code TYPE string
                iv_posting_date TYPE string
                iv_document_date TYPE string
                iv_currency     TYPE string
                iv_header_text  TYPE string
                iv_gl_account   TYPE string
                iv_doc_1        TYPE string
                iv_year_1       TYPE string
                iv_item_1       TYPE string
                iv_doc_2        TYPE string
                iv_year_2       TYPE string
                iv_item_2       TYPE string
      EXPORTING ev_success      TYPE abap_bool
                ev_clearing_doc TYPE string
                ev_message      TYPE string.

ENDCLASS.



CLASS ZCL__JEPOSTNCLEAR IMPLEMENTATION.


  METHOD to_iso_date.
    IF strlen( iv_date ) = 8.
      rv_date = |{ iv_date(4) }-{ iv_date+4(2) }-{ iv_date+6(2) }|.
    ELSE.
      rv_date = iv_date.
    ENDIF.
  ENDMETHOD.


  METHOD clear_items.

    TYPES: BEGIN OF ty_item,
             doc  TYPE string,
             year TYPE string,
             item TYPE string,
           END OF ty_item.

    DATA: lt_items TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY,
          lv_item6 TYPE n LENGTH 6,
          lv_gl_xml TYPE string.

    ev_success = abap_false.

    TRY.

        "------------------------------------------------------------
        " 1. UUID / message ids / timestamps
        "------------------------------------------------------------
        DATA(lv_uuid_x)   = cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ).
        DATA(lv_uuid_hex) = to_lower( |{ lv_uuid_x }| ).
        DATA(lv_uuid)     = |{ lv_uuid_hex+0(8) }-{ lv_uuid_hex+8(4) }-{ lv_uuid_hex+12(4) }-{ lv_uuid_hex+16(4) }-{ lv_uuid_hex+20(12) }|.

        DATA(lv_date) = cl_abap_context_info=>get_system_date( ).
        DATA(lv_time) = cl_abap_context_info=>get_system_time( ).
        DATA(lv_now)  = |{ lv_date(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }T{ lv_time(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }Z|.

        DATA(lv_msg_id)     = |MSG_{ lv_date }_{ lv_uuid_hex+0(12) }|.
        DATA(lv_sub_msg_id) = |SUB_MSG_{ lv_date }_{ lv_uuid_hex+0(12) }|.

        "------------------------------------------------------------
        " 2. Build G/L items to be cleared
        "------------------------------------------------------------
        lt_items = VALUE #(
          ( doc = iv_doc_1 year = iv_year_1 item = iv_item_1 )
          ( doc = iv_doc_2 year = iv_year_2 item = iv_item_2 ) ).

        LOOP AT lt_items ASSIGNING FIELD-SYMBOL(<ls_item>).
          lv_item6 = <ls_item>-item.
          lv_gl_xml = lv_gl_xml &&
            |<GLItems>| &&
            |<CompanyCode>{ escape( val = iv_company_code format = cl_abap_format=>e_xml_text ) }</CompanyCode>| &&
            |<FiscalYear>{ <ls_item>-year }</FiscalYear>| &&
            |<GLAccount>{ escape( val = iv_gl_account format = cl_abap_format=>e_xml_text ) }</GLAccount>| &&
            |<AccountingDocument>{ <ls_item>-doc }</AccountingDocument>| &&
            |<AccountingDocumentItem>{ lv_item6 }</AccountingDocumentItem>| &&
            |</GLItems>|.
        ENDLOOP.

        "------------------------------------------------------------
        " 3. Build SOAP payload
        "------------------------------------------------------------
        DATA(lv_xml) =
          |<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" xmlns:sfin="http://sap.com/xi/SAPSCORE/SFIN">| &&
          |<soapenv:Header/>| &&
          |<soapenv:Body>| &&
          |<sfin:JournalEntryBulkClearingRequest>| &&
          |<MessageHeader>| &&
          |<ID>{ lv_msg_id }</ID>| &&
          |<CreationDateTime>{ lv_now }</CreationDateTime>| &&
          |<TestDataIndicator>false</TestDataIndicator>| &&
          |</MessageHeader>| &&
          |<JournalEntryClearingRequest>| &&
          |<MessageHeader>| &&
          |<ID>{ lv_sub_msg_id }</ID>| &&
          |<CreationDateTime>{ lv_now }</CreationDateTime>| &&
          |<TestDataIndicator/>| &&
          |</MessageHeader>| &&
          |<JournalEntry>| &&
          |<CompanyCode>{ escape( val = iv_company_code format = cl_abap_format=>e_xml_text ) }</CompanyCode>| &&
          |<AccountingDocumentType>SA</AccountingDocumentType>| &&
          |<DocumentDate>{ to_iso_date( iv_document_date ) }</DocumentDate>| &&
          |<PostingDate>{ to_iso_date( iv_posting_date ) }</PostingDate>| &&
          |<CurrencyCode>{ iv_currency }</CurrencyCode>| &&
          |<DocumentHeaderText>{ escape( val = iv_header_text format = cl_abap_format=>e_xml_text ) }</DocumentHeaderText>| &&
          |<CreatedByUser>API</CreatedByUser>| &&
          lv_gl_xml &&
          |</JournalEntry>| &&
          |</JournalEntryClearingRequest>| &&
          |</sfin:JournalEntryBulkClearingRequest>| &&
          |</soapenv:Body>| &&
          |</soapenv:Envelope>|.

        "------------------------------------------------------------
        " 4. Identify tenant and read communication user
        "------------------------------------------------------------
        DATA(lv_system_url) = to_lower( cl_abap_context_info=>get_system_url( ) ).
        REPLACE FIRST OCCURRENCE OF 'https://' IN lv_system_url WITH ''.

        DATA(lv_tenant) = substring_before( val = lv_system_url sub = '.' ).
        REPLACE FIRST OCCURRENCE OF '-api' IN lv_tenant WITH ''.

        IF lv_tenant IS INITIAL.
          ev_message = 'Could not determine current system URL'.
          RETURN.
        ENDIF.

        DATA(lv_pattern) = |%{ lv_tenant }%|.

        SELECT SINGLE tenanturl, commuser, password
          FROM zdt_commuser
          WHERE tenanturl LIKE @lv_pattern
          INTO @DATA(ls_comm).

        IF sy-subrc <> 0.
          ev_message = |No entry found in ZDT_COMMUSER for tenant { lv_tenant }|.
          RETURN.
        ENDIF.

        "------------------------------------------------------------
        " 5. Call SOAP service
        "------------------------------------------------------------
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

        lo_request->set_text( lv_xml ).

        DATA(lo_response)      = lo_http_client->execute( if_web_http_client=>post ).
        DATA(ls_status)        = lo_response->get_status( ).
        DATA(lv_response_text) = lo_response->get_text( ).
        lo_http_client->close( ).

        "------------------------------------------------------------
        " 6. Evaluate response
        "------------------------------------------------------------
        IF ls_status-code <> 200.
          ev_message = |HTTP { ls_status-code } { ls_status-reason }: { lv_response_text }|.
          RETURN.
        ENDIF.

        IF lv_response_text CS '<SeverityCode>3</SeverityCode>'
        OR lv_response_text CS '<SeverityCode>A</SeverityCode>'.
          ev_message = lv_response_text.
          RETURN.
        ENDIF.

        FIND REGEX '<(?:\w+:)?AccountingDocument>(\d+)</'
          IN lv_response_text SUBMATCHES ev_clearing_doc.

        ev_success = abap_true.
        ev_message = 'Cleared successfully'.

      CATCH cx_root INTO DATA(lx_clear).
        ev_message = lx_clear->get_text( ).
    ENDTRY.

  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: ls_payload    TYPE ty_journal_entry_payload,
          lt_je_deep    TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post,
          lv_cid        TYPE abp_behv_cid,
          lv_error_msg  TYPE string,
          lv_msg_text   TYPE string,
          lv_doc_no     TYPE string,
          lv_comp_code  TYPE string,
          lv_fisc_year  TYPE string,
          lv_failed     TYPE abap_bool,
          lv_clr_ok     TYPE abap_bool,
          lv_clr_doc    TYPE string,
          lv_clr_msg    TYPE string,
          lv_clr_status TYPE string.

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    "----------------------------------------------------------------
    " 1. Parse JSON payload
    "----------------------------------------------------------------
    TRY.
        DATA(lv_payload) = request->get_text( ).

        xco_cp_json=>data->from_string(
          lv_payload
        )->write_to(
          REF #( ls_payload ) ).

      CATCH cx_root INTO DATA(lx_json).
        response->set_status( i_code = 400 ).
        response->set_text( |Invalid JSON payload: { lx_json->get_text( ) }| ).
        RETURN.
    ENDTRY.

    "----------------------------------------------------------------
    " 2. Create correlation ID
    "----------------------------------------------------------------
    TRY.
        lv_cid = to_upper( cl_uuid_factory=>create_system_uuid( )->create_uuid_x16( ) ).

      CATCH cx_uuid_error INTO DATA(lx_uuid).
        response->set_status( i_code = 500 ).
        response->set_text( lx_uuid->get_text( ) ).
        RETURN.
    ENDTRY.

    "----------------------------------------------------------------
    " 3. Build deep structure for POST action
    "----------------------------------------------------------------
    APPEND INITIAL LINE TO lt_je_deep ASSIGNING FIELD-SYMBOL(<je_deep>).

    <je_deep>-%cid                                = lv_cid.
    <je_deep>-%param-companycode                  = ls_payload-companycode.
    <je_deep>-%param-businesstransactiontype      = ls_payload-businesstransactiontype.
    <je_deep>-%param-accountingdocumenttype       = ls_payload-accountingdocumenttype.
    <je_deep>-%param-documentreferenceid          = ls_payload-documentreferenceid.
    <je_deep>-%param-createdbyuser                = cl_abap_context_info=>get_user_technical_name( ).
    <je_deep>-%param-documentdate                 = ls_payload-documentdate.
    <je_deep>-%param-postingdate                  = ls_payload-postingdate.
    <je_deep>-%param-taxdeterminationdate         = ls_payload-taxdeterminationdate.
    <je_deep>-%param-accountingdocumentheadertext = ls_payload-accountingdocumentheadertext.

    <je_deep>-%param-_glitems = VALUE #(
      FOR ls_pl IN ls_payload-_glitems
      (
        glaccountlineitem   = ls_pl-glaccountlineitem
        glaccount           = ls_pl-glaccount
        housebank           = ls_pl-housebank
        housebankaccount    = ls_pl-housebankaccount
        businessplace       = ls_pl-businessplace
        costcenter          = ls_pl-costcenter
        assignmentreference = ls_pl-assignmentreference
        _currencyamount     = VALUE #(
          FOR ls_c IN ls_pl-_currencyamount
          (
            currencyrole           = ls_c-currencyrole
            currency               = ls_c-currency
            journalentryitemamount = ls_c-journalentryitemamount
          )
        )
      )
    ).

    "----------------------------------------------------------------
    " 4. MODIFY ENTITIES (EXECUTE post)
    "----------------------------------------------------------------
    TRY.
        MODIFY ENTITIES OF i_journalentrytp
          ENTITY journalentry
          EXECUTE post FROM lt_je_deep
          FAILED   DATA(ls_failed_deep)
          REPORTED DATA(ls_reported_deep)
          MAPPED   DATA(ls_mapped_deep).

      CATCH cx_root INTO DATA(lx_post).
        ROLLBACK ENTITIES.
        response->set_status( i_code = 500 ).
        response->set_text( lx_post->get_longtext( ) ).
        RETURN.
    ENDTRY.

    IF ls_failed_deep IS NOT INITIAL.

      LOOP AT ls_reported_deep-journalentry ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
        IF <ls_reported_deep>-%msg IS BOUND.
          lv_msg_text = <ls_reported_deep>-%msg->if_message~get_text( ).
          lv_error_msg = COND string(
            WHEN lv_error_msg IS INITIAL
            THEN lv_msg_text
            ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }| ).
        ENDIF.
      ENDLOOP.

      ROLLBACK ENTITIES.

      response->set_status( i_code = 500 ).
      response->set_text(
        COND string(
          WHEN lv_error_msg IS NOT INITIAL
          THEN lv_error_msg
          ELSE 'Journal entry post request failed.' ) ).
      RETURN.

    ENDIF.

    "----------------------------------------------------------------
    " 5. COMMIT ENTITIES (single BEGIN ... END block)
    "----------------------------------------------------------------
    CLEAR lv_error_msg.

    COMMIT ENTITIES BEGIN
      RESPONSE OF i_journalentrytp
      FAILED   DATA(ls_commit_failed)
      REPORTED DATA(ls_commit_reported).

    IF ls_commit_failed IS NOT INITIAL.
      lv_failed = abap_true.
    ENDIF.

    LOOP AT ls_commit_reported-journalentry ASSIGNING FIELD-SYMBOL(<ls_commit_rep>).

      IF <ls_commit_rep>-%msg IS BOUND.
        lv_msg_text = <ls_commit_rep>-%msg->if_message~get_text( ).
        lv_error_msg = COND string(
          WHEN lv_error_msg IS INITIAL
          THEN lv_msg_text
          ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }| ).
      ENDIF.

      IF lv_doc_no IS INITIAL AND <ls_commit_rep>-accountingdocument IS NOT INITIAL.
        lv_doc_no    = <ls_commit_rep>-accountingdocument.
        lv_comp_code = <ls_commit_rep>-companycode.
        lv_fisc_year = <ls_commit_rep>-fiscalyear.
      ENDIF.

    ENDLOOP.

    COMMIT ENTITIES END.

    IF lv_failed = abap_true.

      ROLLBACK ENTITIES.

      response->set_status( i_code = 500 ).
      response->set_text(
        COND string(
          WHEN lv_error_msg IS NOT INITIAL
          THEN lv_error_msg
          ELSE 'Journal entry commit failed.' ) ).
      RETURN.

    ENDIF.

    "----------------------------------------------------------------
    " 6. Clear original bank line against the new journal entry
    "    (the new entry is already committed at this point)
    "----------------------------------------------------------------
    IF lv_doc_no IS INITIAL
    OR lv_fisc_year IS INITIAL
    OR ls_payload-cleardocument IS INITIAL
    OR ls_payload-cleardocumentitem IS INITIAL
    OR ls_payload-clearfiscalyear IS INITIAL.

      lv_clr_status = 'SKIPPED'.
      lv_clr_msg    = 'Clearing skipped: document number, fiscal year or clearing reference is missing'.

    ELSE.

      clear_items(
        EXPORTING
          iv_company_code  = COND #( WHEN lv_comp_code IS NOT INITIAL THEN lv_comp_code ELSE ls_payload-companycode )
          iv_posting_date  = ls_payload-postingdate
          iv_document_date = ls_payload-documentdate
          iv_currency      = COND #( WHEN VALUE string( ls_payload-_glitems[ 1 ]-_currencyamount[ 1 ]-currency OPTIONAL ) IS NOT INITIAL
                                     THEN VALUE string( ls_payload-_glitems[ 1 ]-_currencyamount[ 1 ]-currency OPTIONAL )
                                     ELSE 'INR' )
          iv_header_text   = ls_payload-accountingdocumentheadertext
          iv_gl_account    = VALUE string( ls_payload-_glitems[ 1 ]-glaccount OPTIONAL )
          " original bank document
          iv_doc_1         = ls_payload-cleardocument
          iv_year_1        = ls_payload-clearfiscalyear
          iv_item_1        = ls_payload-cleardocumentitem
          " newly created journal entry, line 001
          iv_doc_2         = lv_doc_no
          iv_year_2        = lv_fisc_year
          iv_item_2        = '1'
        IMPORTING
          ev_success       = lv_clr_ok
          ev_clearing_doc  = lv_clr_doc
          ev_message       = lv_clr_msg ).

      lv_clr_status = COND #( WHEN lv_clr_ok = abap_true THEN 'SUCCESS' ELSE 'ERROR' ).

    ENDIF.

    "----------------------------------------------------------------
    " 7. Response to frontend
    "----------------------------------------------------------------
    response->set_status( i_code = 200 ).
    response->set_header_field(
      i_name  = 'Content-Type'
      i_value = 'application/json' ).
    response->set_text(
      |\{"AccountingDocument":"{ lv_doc_no }",| &&
      |"CompanyCode":"{ lv_comp_code }",| &&
      |"FiscalYear":"{ lv_fisc_year }",| &&
      |"ClearingStatus":"{ lv_clr_status }",| &&
      |"ClearingDocument":"{ lv_clr_doc }",| &&
      |"ClearingMessage":"{ escape( val = lv_clr_msg format = cl_abap_format=>e_json_string ) }"\}| ).

  ENDMETHOD.
ENDCLASS.
