*CLASS zcl_hs_journalentrycreate DEFINITION
*  PUBLIC
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension.
*
*    TYPES:
*      BEGIN OF ty_invoice,
*        invoice             TYPE string,
*        fiscalyear          TYPE string,
*        customer            TYPE string,
*        grossamount         TYPE string,
*        tdsamount           TYPE string,
*        netamount           TYPE string,
*        roundoffamount      TYPE string,
*        assignmentreference TYPE string,
*        documentitemtext    TYPE string,
*        withholdingtaxtype  TYPE string,
*        withholdingtaxcode  TYPE string,
*        profitcenter        TYPE string,
*      END OF ty_invoice.
*
*    TYPES tt_invoice TYPE STANDARD TABLE OF ty_invoice
*      WITH EMPTY KEY.
*
*    TYPES:
*      BEGIN OF ty_payload,
*        companycode                  TYPE string,
*        businesstransactiontype      TYPE string,
*        accountingdocument           TYPE string,
*        accountingdocumenttype       TYPE string,
*        ledgergroup                  TYPE string,
*        documentreferenceid          TYPE string,
*        accountingdocumentheadertext TYPE string,
*        clearingtext                 TYPE string,
*        createdbyuser                TYPE string,
*        documentdate                 TYPE string,
*        postingdate                  TYPE string,
*        taxreportingdate             TYPE string,
*        taxdeterminationdate         TYPE string,
*        taxfulfillmentdate           TYPE string,
*        invoicereceiptdate           TYPE string,
*        exchangeratedate             TYPE string,
*        reference1indocumentheader   TYPE string,
*        reference2indocumentheader   TYPE string,
*        plannedreversaldate          TYPE string,
*        postingfiscalperiod          TYPE string,
*        bankglaccount                TYPE string,
*        customerglaccount            TYPE string,
*        tdsglaccount                 TYPE string,
*        roundoffglaccount            TYPE string,
*        housebank                    TYPE string,
*        housebankaccount             TYPE string,
*        currency                     TYPE string,
*        businessplace                TYPE string,
*        profitcenter                 TYPE string,
*        _invoices                    TYPE tt_invoice,
*      END OF ty_payload.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*
*ENDCLASS.
*
*
*
*CLASS ZCL_HS_JOURNALENTRYCREATE IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA:
*      wa_req                TYPE ty_payload,
*      lv_payload            TYPE string,
*      lv_error_msg          TYPE string,
*      lv_msg_text           TYPE string,
*      lv_accountingdocument TYPE string,
*      lv_companycode        TYPE string,
*      lv_fiscalyear         TYPE string.
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Origin'
*      i_value = '*'
*    ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Credentials'
*      i_value = 'true'
*    ).
*
*    TRY.
*
*        lv_payload = request->get_text( ).
*
*        xco_cp_json=>data->from_string(
*          lv_payload
*        )->write_to(
*          REF #( wa_req )
*        ).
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
*
*    IF wa_req-companycode IS INITIAL
*       OR wa_req-accountingdocumenttype IS INITIAL
*       OR wa_req-documentdate IS INITIAL
*       OR wa_req-postingdate IS INITIAL
*       OR wa_req-currency IS INITIAL.
*
*      response->set_status( i_code = 400 ).
*
*      response->set_text(
*        'Company code, document type, document date, posting date, and currency are required.'
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    IF wa_req-bankglaccount IS INITIAL
*       OR wa_req-tdsglaccount IS INITIAL.
*
*      response->set_status( i_code = 400 ).
*
*      response->set_text(
*        'Bank G/L account and TDS G/L account are required.'
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    IF wa_req-_invoices IS INITIAL.
*
*      response->set_status( i_code = 400 ).
*      response->set_text( 'No invoices were provided.' ).
*      RETURN.
*
*    ENDIF.
*
*    DATA(lv_user) =
*      COND string(
*        WHEN wa_req-createdbyuser IS NOT INITIAL
*        THEN wa_req-createdbyuser
*        ELSE sy-uname
*      ).
*
*    DATA:
*      lv_total_gross     TYPE decfloat34 VALUE 0,
*      lv_total_tds       TYPE decfloat34 VALUE 0,
*      lv_total_roundoff  TYPE decfloat34 VALUE 0,
*      lv_total_bank      TYPE decfloat34 VALUE 0,
*      lv_customer        TYPE string,
*      lv_profitcenter    TYPE string,
*      lv_invoice_list    TYPE string,
*      lv_assignment_list TYPE string.
*
*    LOOP AT wa_req-_invoices INTO DATA(ls_invoice).
*
*      DATA(lv_gross) =
*        CONV decfloat34( ls_invoice-grossamount ).
*
*      DATA(lv_tds) =
*        CONV decfloat34( ls_invoice-tdsamount ).
*
*      DATA(lv_roundoff) =
*        COND decfloat34(
*          WHEN ls_invoice-roundoffamount IS NOT INITIAL
*          THEN CONV decfloat34( ls_invoice-roundoffamount )
*          ELSE 0
*        ).
*
*      DATA(lv_net) =
*        lv_gross - lv_tds - lv_roundoff.
*
*      IF ls_invoice-invoice IS INITIAL.
*
*        response->set_status( i_code = 400 ).
*        response->set_text( 'Invoice number is required.' ).
*        RETURN.
*
*      ENDIF.
*
*      IF ls_invoice-customer IS INITIAL.
*
*        response->set_status( i_code = 400 ).
*
*        response->set_text(
*          |Customer is required for invoice { ls_invoice-invoice }.|
*        ).
*
*        RETURN.
*
*      ENDIF.
*
*      IF lv_gross <= 0.
*
*        response->set_status( i_code = 400 ).
*
*        response->set_text(
*          |Gross amount must be greater than zero for invoice { ls_invoice-invoice }.|
*        ).
*
*        RETURN.
*
*      ENDIF.
*
*      IF lv_tds < 0
*         OR lv_tds > lv_gross.
*
*        response->set_status( i_code = 400 ).
*
*        response->set_text(
*          |Invalid TDS amount for invoice { ls_invoice-invoice }.|
*        ).
*
*        RETURN.
*
*      ENDIF.
*
*      IF lv_net < 0.
*
*        response->set_status( i_code = 400 ).
*
*        response->set_text(
*          |Net amount cannot be negative for invoice { ls_invoice-invoice } once TDS and round-off are applied.|
*        ).
*
*        RETURN.
*
*      ENDIF.
*
*      IF ls_invoice-netamount IS NOT INITIAL.
*
*        DATA(lv_payload_net) =
*          CONV decfloat34( ls_invoice-netamount ).
*
*        IF lv_payload_net <> lv_net.
*
*          response->set_status( i_code = 400 ).
*
*          response->set_text(
*            |Invalid net amount for invoice { ls_invoice-invoice }. Expected { lv_net }.|
*          ).
*
*          RETURN.
*
*        ENDIF.
*
*      ENDIF.
*
*      IF lv_customer IS INITIAL.
*
*        lv_customer =
*          ls_invoice-customer.
*
*      ELSEIF lv_customer <> ls_invoice-customer.
*
*        response->set_status( i_code = 400 ).
*
*        response->set_text(
*          |All invoices must have the same customer for a consolidated customer line. Invoice { ls_invoice-invoice } has customer { ls_invoice-customer }, but expected { lv_customer }.|
*        ).
*
*        RETURN.
*
*      ENDIF.
*
*      IF lv_profitcenter IS INITIAL
*         AND ls_invoice-profitcenter IS NOT INITIAL.
*
*        lv_profitcenter =
*          ls_invoice-profitcenter.
*
*      ENDIF.
*
*      lv_total_gross =
*        lv_total_gross + lv_gross.
*
*      lv_total_tds =
*        lv_total_tds + lv_tds.
*
*      lv_total_roundoff =
*        lv_total_roundoff + lv_roundoff.
*
*      lv_total_bank =
*        lv_total_bank + lv_net.
*
*      IF lv_invoice_list IS INITIAL.
*
*        lv_invoice_list =
*          ls_invoice-invoice.
*
*      ELSE.
*
*        lv_invoice_list =
*          |{ lv_invoice_list },{ ls_invoice-invoice }|.
*
*      ENDIF.
*
*      IF ls_invoice-assignmentreference IS NOT INITIAL.
*
*        IF lv_assignment_list IS INITIAL.
*
*          lv_assignment_list =
*            ls_invoice-assignmentreference.
*
*        ELSE.
*
*          lv_assignment_list =
*            |{ lv_assignment_list },{ ls_invoice-assignmentreference }|.
*
*        ENDIF.
*
*      ENDIF.
*
*    ENDLOOP.
*
*    IF wa_req-profitcenter IS NOT INITIAL.
*      lv_profitcenter = wa_req-profitcenter.
*    ENDIF.
*
*    IF lv_profitcenter IS INITIAL.
*
*      response->set_status( i_code = 400 ).
*
*      response->set_text(
*        'Profit center is required for the consolidated bank line.'
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    IF lv_total_roundoff <> 0
*       AND wa_req-roundoffglaccount IS INITIAL.
*
*      response->set_status( i_code = 400 ).
*
*      response->set_text(
*        'Round-off G/L account is required when a round-off amount is present.'
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    IF lv_total_gross <> lv_total_bank + lv_total_tds + lv_total_roundoff.
*
*      response->set_status( i_code = 400 ).
*
*      response->set_text(
*        |Payment is not balanced. Gross={ lv_total_gross }, Bank={ lv_total_bank }, TDS={ lv_total_tds }, RoundOff={ lv_total_roundoff }|
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    DATA:
*      lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post,
*      lv_cid     TYPE abp_behv_cid.
*
*    TRY.
*
*        lv_cid =
*          to_upper(
*            cl_uuid_factory=>create_system_uuid(
*            )->create_uuid_x16( )
*          ).
*
*      CATCH cx_uuid_error INTO DATA(lx_uuid).
*
*        response->set_status( i_code = 500 ).
*        response->set_text( lx_uuid->get_text( ) ).
*        RETURN.
*
*    ENDTRY.
*
*    APPEND INITIAL LINE TO lt_je_deep
*      ASSIGNING FIELD-SYMBOL(<je_deep>).
*
*    <je_deep>-%cid =
*      lv_cid.
*
*    <je_deep>-%param-companycode =
*      wa_req-companycode.
*
*    <je_deep>-%param-businesstransactiontype =
*      wa_req-businesstransactiontype.
*
*    <je_deep>-%param-accountingdocumenttype =
*      wa_req-accountingdocumenttype.
*
*    <je_deep>-%param-documentreferenceid =
*      wa_req-documentreferenceid.
*
*    <je_deep>-%param-accountingdocumentheadertext =
*      wa_req-accountingdocumentheadertext.
*
*    <je_deep>-%param-createdbyuser =
*      lv_user.
*
*    <je_deep>-%param-documentdate =
*      wa_req-documentdate.
*
*    <je_deep>-%param-postingdate =
*      wa_req-postingdate.
*
*    DATA lt_glitems LIKE <je_deep>-%param-_glitems.
*    DATA lt_aritems LIKE <je_deep>-%param-_aritems.
*
*    DATA ls_glitem LIKE LINE OF lt_glitems.
*    DATA ls_aritem LIKE LINE OF lt_aritems.
*
*    "------------------------------------------------------------
*    " 001 - Consolidated bank G/L debit
*    "------------------------------------------------------------
*    CLEAR ls_glitem.
*
*    ls_glitem-glaccountlineitem =
*      '001'.
*
*    ls_glitem-glaccount =
*      |{ wa_req-bankglaccount ALPHA = IN }|.
*
*    ls_glitem-housebank =
*      wa_req-housebank.
*
*    ls_glitem-housebankaccount =
*      wa_req-housebankaccount.
*
*    ls_glitem-profitcenter =
*      lv_profitcenter.
*
*    ls_glitem-documentitemtext =
*      COND string(
*        WHEN wa_req-accountingdocumentheadertext IS NOT INITIAL
*        THEN wa_req-accountingdocumentheadertext
*        ELSE 'Bulk Incoming Payment'
*      ).
*
*    ls_glitem-assignmentreference =
*      COND string(
*        WHEN wa_req-documentreferenceid IS NOT INITIAL
*        THEN wa_req-documentreferenceid
*        ELSE lv_invoice_list
*      ).
*
*    APPEND INITIAL LINE TO ls_glitem-_currencyamount
*      ASSIGNING FIELD-SYMBOL(<ls_bank_curr>).
*
*    <ls_bank_curr>-currencyrole =
*      '00'.
*
*    <ls_bank_curr>-journalentryitemamount =
*      lv_total_bank.
*
*    <ls_bank_curr>-currency =
*      wa_req-currency.
*
*    APPEND ls_glitem TO lt_glitems.
*
*    "------------------------------------------------------------
*    " 002 - Consolidated TDS G/L debit
*    "------------------------------------------------------------
*    CLEAR ls_glitem.
*
*    ls_glitem-glaccountlineitem =
*      '002'.
*
*    ls_glitem-glaccount =
*      |{ wa_req-tdsglaccount ALPHA = IN }|.
*
*    ls_glitem-profitcenter =
*      lv_profitcenter.
*
*    ls_glitem-documentitemtext =
*      |TDS Receivable - invoices { lv_invoice_list }|.
*
*    ls_glitem-assignmentreference =
*      COND string(
*        WHEN wa_req-documentreferenceid IS NOT INITIAL
*        THEN wa_req-documentreferenceid
*        WHEN lv_assignment_list IS NOT INITIAL
*        THEN lv_assignment_list
*        ELSE lv_invoice_list
*      ).
*
*    APPEND INITIAL LINE TO ls_glitem-_currencyamount
*      ASSIGNING FIELD-SYMBOL(<ls_tds_curr>).
*
*    <ls_tds_curr>-currencyrole =
*      '00'.
*
*    <ls_tds_curr>-journalentryitemamount =
*      lv_total_tds.
*
*    <ls_tds_curr>-currency =
*      wa_req-currency.
*
*    APPEND ls_glitem TO lt_glitems.
*
*    "------------------------------------------------------------
*    " 003 - Consolidated round-off G/L line (debit/credit per sign)
*    "------------------------------------------------------------
*    IF lv_total_roundoff <> 0.
*
*      CLEAR ls_glitem.
*
*      ls_glitem-glaccountlineitem =
*        '003'.
*
*      ls_glitem-glaccount =
*        |{ wa_req-roundoffglaccount ALPHA = IN }|.
*
*      ls_glitem-profitcenter =
*        lv_profitcenter.
*
*      ls_glitem-documentitemtext =
*        |Round Off - invoices { lv_invoice_list }|.
*
*      ls_glitem-assignmentreference =
*        COND string(
*          WHEN wa_req-documentreferenceid IS NOT INITIAL
*          THEN wa_req-documentreferenceid
*          WHEN lv_assignment_list IS NOT INITIAL
*          THEN lv_assignment_list
*          ELSE lv_invoice_list
*        ).
*
*      APPEND INITIAL LINE TO ls_glitem-_currencyamount
*        ASSIGNING FIELD-SYMBOL(<ls_roundoff_curr>).
*
*      <ls_roundoff_curr>-currencyrole =
*        '00'.
*
*      <ls_roundoff_curr>-journalentryitemamount =
*        lv_total_roundoff.
*
*      <ls_roundoff_curr>-currency =
*        wa_req-currency.
*
*      APPEND ls_glitem TO lt_glitems.
*
*    ENDIF.
*
*    "------------------------------------------------------------
*    " 004 - Consolidated customer credit
*    "------------------------------------------------------------
*    CLEAR ls_aritem.
*
*    ls_aritem-glaccountlineitem =
*      '004'.
*
*    ls_aritem-customer =
*      lv_customer.
*
*    ls_aritem-documentitemtext =
*      |Incoming payment - invoices { lv_invoice_list }|.
*
*    ls_aritem-assignmentreference =
*      COND string(
*        WHEN wa_req-documentreferenceid IS NOT INITIAL
*        THEN wa_req-documentreferenceid
*        WHEN lv_assignment_list IS NOT INITIAL
*        THEN lv_assignment_list
*        ELSE lv_invoice_list
*      ).
*
*    APPEND INITIAL LINE TO ls_aritem-_currencyamount
*      ASSIGNING FIELD-SYMBOL(<ls_customer_curr>).
*
*    <ls_customer_curr>-currencyrole =
*      '00'.
*
*    <ls_customer_curr>-journalentryitemamount =
*      lv_total_gross * -1.
*
*    <ls_customer_curr>-currency =
*      wa_req-currency.
*
*    APPEND ls_aritem TO lt_aritems.
*
*    <je_deep>-%param-_glitems =
*      lt_glitems.
*
*    <je_deep>-%param-_aritems =
*      lt_aritems.
*
*    TRY.
*
*        MODIFY ENTITIES OF i_journalentrytp
*          ENTITY journalentry
*          EXECUTE post FROM lt_je_deep
*          FAILED   DATA(ls_failed_deep)
*          REPORTED DATA(ls_reported_deep)
*          MAPPED   DATA(ls_mapped_deep).
*
*      CATCH cx_root INTO DATA(lx_post).
*
*        response->set_status( i_code = 500 ).
*        response->set_text( lx_post->get_longtext( ) ).
*        RETURN.
*
*    ENDTRY.
*
*    IF ls_failed_deep IS NOT INITIAL.
*
*      CLEAR lv_error_msg.
*
*      LOOP AT ls_reported_deep-journalentry
*        ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).
*
*        IF <ls_reported_deep>-%msg IS BOUND.
*
*          DATA(lo_deep_msg) =
*            <ls_reported_deep>-%msg.
*
*          lv_msg_text =
*            lo_deep_msg->if_message~get_text( ).
*
*          lv_error_msg =
*            COND string(
*              WHEN lv_error_msg IS INITIAL
*              THEN lv_msg_text
*              ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }|
*            ).
*
*        ENDIF.
*
*      ENDLOOP.
*
*      response->set_status( i_code = 500 ).
*
*      response->set_text(
*        COND string(
*          WHEN lv_error_msg IS NOT INITIAL
*          THEN lv_error_msg
*          ELSE 'Journal entry post request failed.'
*        )
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    COMMIT ENTITIES BEGIN
*      RESPONSE OF i_journalentrytp
*      FAILED   DATA(lt_commit_failed)
*      REPORTED DATA(lt_commit_reported).
*
*    COMMIT ENTITIES END.
*
*    IF lt_commit_failed IS NOT INITIAL.
*
*      CLEAR lv_error_msg.
*
*      LOOP AT lt_commit_reported-journalentry
*        ASSIGNING FIELD-SYMBOL(<ls_commit_reported>).
*
*        IF <ls_commit_reported>-%msg IS BOUND.
*
*          DATA(lo_commit_msg) =
*            <ls_commit_reported>-%msg.
*
*          lv_msg_text =
*            lo_commit_msg->if_message~get_text( ).
*
*          lv_error_msg =
*            COND string(
*              WHEN lv_error_msg IS INITIAL
*              THEN lv_msg_text
*              ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }|
*            ).
*
*        ENDIF.
*
*      ENDLOOP.
*
*      response->set_status( i_code = 500 ).
*
*      response->set_text(
*        COND string(
*          WHEN lv_error_msg IS NOT INITIAL
*          THEN lv_error_msg
*          ELSE 'Journal entry commit failed.'
*        )
*      ).
*
*      RETURN.
*
*    ENDIF.
*
*    "Read the journal entry identifier returned in the commit response.
*    LOOP AT lt_commit_reported-journalentry
*      ASSIGNING FIELD-SYMBOL(<ls_commit_success>).
*
*      ASSIGN COMPONENT 'ACCOUNTINGDOCUMENT'
*        OF STRUCTURE <ls_commit_success>
*        TO FIELD-SYMBOL(<lv_docno>).
*
*      IF sy-subrc = 0
*         AND <lv_docno> IS ASSIGNED
*         AND <lv_docno> IS NOT INITIAL.
*
*        lv_accountingdocument =
*          |{ <lv_docno> }|.
*
*      ENDIF.
*
*      ASSIGN COMPONENT 'COMPANYCODE'
*        OF STRUCTURE <ls_commit_success>
*        TO FIELD-SYMBOL(<lv_bukrs>).
*
*      IF sy-subrc = 0
*         AND <lv_bukrs> IS ASSIGNED
*         AND <lv_bukrs> IS NOT INITIAL.
*
*        lv_companycode =
*          |{ <lv_bukrs> }|.
*
*      ENDIF.
*
*      ASSIGN COMPONENT 'FISCALYEAR'
*        OF STRUCTURE <ls_commit_success>
*        TO FIELD-SYMBOL(<lv_gjahr>).
*
*      IF sy-subrc = 0
*         AND <lv_gjahr> IS ASSIGNED
*         AND <lv_gjahr> IS NOT INITIAL.
*
*        lv_fiscalyear =
*          |{ <lv_gjahr> }|.
*
*      ENDIF.
*
*      IF <ls_commit_success>-%msg IS BOUND.
*
*        DATA(lo_success_msg) =
*          <ls_commit_success>-%msg.
*
*        lv_msg_text =
*          lo_success_msg->if_message~get_text( ).
*
*      ENDIF.
*
*    ENDLOOP.
*
*    "Fallback to action MAPPED response if applicable in your release.
*    IF lv_accountingdocument IS INITIAL.
*
*      LOOP AT ls_mapped_deep-journalentry
*        ASSIGNING FIELD-SYMBOL(<ls_mapped_success>).
*
*        ASSIGN COMPONENT 'ACCOUNTINGDOCUMENT'
*          OF STRUCTURE <ls_mapped_success>
*          TO FIELD-SYMBOL(<lv_mapped_docno>).
*
*        IF sy-subrc = 0
*           AND <lv_mapped_docno> IS ASSIGNED
*           AND <lv_mapped_docno> IS NOT INITIAL.
*
*          lv_accountingdocument =
*            |{ <lv_mapped_docno> }|.
*
*        ENDIF.
*
*      ENDLOOP.
*
*    ENDIF.
*
*    IF lv_companycode IS INITIAL.
*      lv_companycode = wa_req-companycode.
*    ENDIF.
*
*    IF lv_fiscalyear IS INITIAL
*       AND wa_req-postingdate IS NOT INITIAL.
*
*      lv_fiscalyear =
*        wa_req-postingdate(4).
*
*    ENDIF.
*
*    response->set_status( i_code = 201 ).
*
*    IF lv_accountingdocument IS NOT INITIAL.
*
**      response->set_text(
**        |Journal Entry posted successfully. | &&
**        |Document Number: { lv_accountingdocument }; | &&
**        |Company Code: { lv_companycode }; | &&
**        |Fiscal Year: { lv_fiscalyear }; | &&
**        |Gross={ lv_total_gross }, TDS={ lv_total_tds }, RoundOff={ lv_total_roundoff }, Bank={ lv_total_bank }|
**      ).
*        response->set_text(
*            lv_accountingdocument
*        ).
*
*    ELSE.
*
*      response->set_text(
*        |Journal Entry posted successfully. | &&
*        |Gross={ lv_total_gross }, TDS={ lv_total_tds }, RoundOff={ lv_total_roundoff }, Bank={ lv_total_bank }. | &&
*        |The document number was not returned in the RAP response.|
*      ).
*
*    ENDIF.
*
*  ENDMETHOD.
*ENDCLASS.



CLASS zcl_hs_journalentrycreate DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.

    TYPES:
      BEGIN OF ty_invoice,
        invoice             TYPE string,
        fiscalyear          TYPE string,
        customer            TYPE string,
        grossamount         TYPE string,
        tdsamount           TYPE string,
        netamount           TYPE string,
        roundoffamount      TYPE string,
        discountamount      TYPE string,
        assignmentreference TYPE string,
        documentitemtext    TYPE string,
        withholdingtaxtype  TYPE string,
        withholdingtaxcode  TYPE string,
        profitcenter        TYPE string,
      END OF ty_invoice.

    TYPES tt_invoice TYPE STANDARD TABLE OF ty_invoice
      WITH EMPTY KEY.

    TYPES:
      BEGIN OF ty_payload,
        companycode                  TYPE string,
        businesstransactiontype      TYPE string,
        accountingdocument           TYPE string,
        accountingdocumenttype       TYPE string,
        ledgergroup                  TYPE string,
        documentreferenceid          TYPE string,
        accountingdocumentheadertext TYPE string,
        clearingtext                 TYPE string,
        createdbyuser                TYPE string,
        documentdate                 TYPE string,
        postingdate                  TYPE string,
        taxreportingdate             TYPE string,
        taxdeterminationdate         TYPE string,
        taxfulfillmentdate           TYPE string,
        invoicereceiptdate           TYPE string,
        exchangeratedate             TYPE string,
        reference1indocumentheader   TYPE string,
        reference2indocumentheader   TYPE string,
        plannedreversaldate          TYPE string,
        postingfiscalperiod          TYPE string,
        bankglaccount                TYPE string,
        customerglaccount            TYPE string,
        tdsglaccount                 TYPE string,
        roundoffglaccount            TYPE string,
        discountglaccount            TYPE string,
        housebank                    TYPE string,
        housebankaccount             TYPE string,
        currency                     TYPE string,
        businessplace                TYPE string,
        profitcenter                 TYPE string,
        _invoices                    TYPE tt_invoice,
      END OF ty_payload.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_HS_JOURNALENTRYCREATE IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA:
      wa_req                TYPE ty_payload,
      lv_payload            TYPE string,
      lv_error_msg          TYPE string,
      lv_msg_text           TYPE string,
      lv_accountingdocument TYPE string,
      lv_companycode        TYPE string,
      lv_fiscalyear         TYPE string.

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*'
    ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true'
    ).

    TRY.

        lv_payload = request->get_text( ).

        xco_cp_json=>data->from_string(
          lv_payload
        )->write_to(
          REF #( wa_req )
        ).

      CATCH cx_root INTO DATA(lx_json).

        response->set_status( i_code = 400 ).

        response->set_text(
          |Invalid JSON payload: { lx_json->get_text( ) }|
        ).

        RETURN.

    ENDTRY.

    IF wa_req-companycode IS INITIAL
       OR wa_req-accountingdocumenttype IS INITIAL
       OR wa_req-documentdate IS INITIAL
       OR wa_req-postingdate IS INITIAL
       OR wa_req-currency IS INITIAL.

      response->set_status( i_code = 400 ).

      response->set_text(
        'Company code, document type, document date, posting date, and currency are required.'
      ).

      RETURN.

    ENDIF.

    IF wa_req-bankglaccount IS INITIAL
       OR wa_req-tdsglaccount IS INITIAL.

      response->set_status( i_code = 400 ).

      response->set_text(
        'Bank G/L account and TDS G/L account are required.'
      ).

      RETURN.

    ENDIF.

    IF wa_req-_invoices IS INITIAL.

      response->set_status( i_code = 400 ).
      response->set_text( 'No invoices were provided.' ).
      RETURN.

    ENDIF.

    DATA(lv_user) =
      COND string(
        WHEN wa_req-createdbyuser IS NOT INITIAL
        THEN wa_req-createdbyuser
        ELSE sy-uname
      ).

    DATA:
      lv_total_gross     TYPE decfloat34 VALUE 0,
      lv_total_tds       TYPE decfloat34 VALUE 0,
      lv_total_roundoff  TYPE decfloat34 VALUE 0,
      lv_total_discount  TYPE decfloat34 VALUE 0,
      lv_total_bank      TYPE decfloat34 VALUE 0,
      lv_customer        TYPE string,
      lv_profitcenter    TYPE string,
      lv_invoice_list    TYPE string,
      lv_assignment_list TYPE string.

    LOOP AT wa_req-_invoices INTO DATA(ls_invoice).

      DATA(lv_gross) =
        CONV decfloat34( ls_invoice-grossamount ).

      DATA(lv_tds) =
        CONV decfloat34( ls_invoice-tdsamount ).

      DATA(lv_roundoff) =
        COND decfloat34(
          WHEN ls_invoice-roundoffamount IS NOT INITIAL
          THEN CONV decfloat34( ls_invoice-roundoffamount )
          ELSE 0
        ).

      DATA(lv_discount) =
        COND decfloat34(
          WHEN ls_invoice-discountamount IS NOT INITIAL
          THEN CONV decfloat34( ls_invoice-discountamount )
          ELSE 0
        ).

      DATA(lv_net) =
        lv_gross - lv_tds - lv_roundoff - lv_discount.

      IF ls_invoice-invoice IS INITIAL.

        response->set_status( i_code = 400 ).
        response->set_text( 'Invoice number is required.' ).
        RETURN.

      ENDIF.

      IF ls_invoice-customer IS INITIAL.

        response->set_status( i_code = 400 ).

        response->set_text(
          |Customer is required for invoice { ls_invoice-invoice }.|
        ).

        RETURN.

      ENDIF.

      IF lv_gross <= 0.

        response->set_status( i_code = 400 ).

        response->set_text(
          |Gross amount must be greater than zero for invoice { ls_invoice-invoice }.|
        ).

        RETURN.

      ENDIF.

      IF lv_tds < 0
         OR lv_tds > lv_gross.

        response->set_status( i_code = 400 ).

        response->set_text(
          |Invalid TDS amount for invoice { ls_invoice-invoice }.|
        ).

        RETURN.

      ENDIF.

      IF lv_discount < 0
         OR lv_discount > lv_gross.

        response->set_status( i_code = 400 ).

        response->set_text(
          |Invalid discount amount for invoice { ls_invoice-invoice }.|
        ).

        RETURN.

      ENDIF.

      IF lv_net < 0.

        response->set_status( i_code = 400 ).

        response->set_text(
          |Net amount cannot be negative for invoice { ls_invoice-invoice } once TDS, round-off and discount are applied.|
        ).

        RETURN.

      ENDIF.

      IF ls_invoice-netamount IS NOT INITIAL.

        DATA(lv_payload_net) =
          CONV decfloat34( ls_invoice-netamount ).

        IF lv_payload_net <> lv_net.

          response->set_status( i_code = 400 ).

          response->set_text(
            |Invalid net amount for invoice { ls_invoice-invoice }. Expected { lv_net }.|
          ).

          RETURN.

        ENDIF.

      ENDIF.

      IF lv_customer IS INITIAL.

        lv_customer =
          ls_invoice-customer.

      ELSEIF lv_customer <> ls_invoice-customer.

        response->set_status( i_code = 400 ).

        response->set_text(
          |All invoices must have the same customer for a consolidated customer line. Invoice { ls_invoice-invoice } has customer { ls_invoice-customer }, but expected { lv_customer }.|
        ).

        RETURN.

      ENDIF.

      IF lv_profitcenter IS INITIAL
         AND ls_invoice-profitcenter IS NOT INITIAL.

        lv_profitcenter =
          ls_invoice-profitcenter.

      ENDIF.

      lv_total_gross =
        lv_total_gross + lv_gross.

      lv_total_tds =
        lv_total_tds + lv_tds.

      lv_total_roundoff =
        lv_total_roundoff + lv_roundoff.

      lv_total_discount =
        lv_total_discount + lv_discount.

      lv_total_bank =
        lv_total_bank + lv_net.

      IF lv_invoice_list IS INITIAL.

        lv_invoice_list =
          ls_invoice-invoice.

      ELSE.

        lv_invoice_list =
          |{ lv_invoice_list },{ ls_invoice-invoice }|.

      ENDIF.

      IF ls_invoice-assignmentreference IS NOT INITIAL.

        IF lv_assignment_list IS INITIAL.

          lv_assignment_list =
            ls_invoice-assignmentreference.

        ELSE.

          lv_assignment_list =
            |{ lv_assignment_list },{ ls_invoice-assignmentreference }|.

        ENDIF.

      ENDIF.

    ENDLOOP.

    IF wa_req-profitcenter IS NOT INITIAL.
      lv_profitcenter = wa_req-profitcenter.
    ENDIF.

    IF lv_profitcenter IS INITIAL.

      response->set_status( i_code = 400 ).

      response->set_text(
        'Profit center is required for the consolidated bank line.'
      ).

      RETURN.

    ENDIF.

    IF lv_total_roundoff <> 0
       AND wa_req-roundoffglaccount IS INITIAL.

      response->set_status( i_code = 400 ).

      response->set_text(
        'Round-off G/L account is required when a round-off amount is present.'
      ).

      RETURN.

    ENDIF.

    IF lv_total_discount <> 0
       AND wa_req-discountglaccount IS INITIAL.

      response->set_status( i_code = 400 ).

      response->set_text(
        'Discount G/L account is required when a discount amount is present.'
      ).

      RETURN.

    ENDIF.

    IF lv_total_gross <> lv_total_bank + lv_total_tds + lv_total_roundoff + lv_total_discount.

      response->set_status( i_code = 400 ).

      response->set_text(
        |Payment is not balanced. Gross={ lv_total_gross }, Bank={ lv_total_bank }, TDS={ lv_total_tds }, RoundOff={ lv_total_roundoff }, Discount={ lv_total_discount }|
      ).

      RETURN.

    ENDIF.

    DATA:
      lt_je_deep TYPE TABLE FOR ACTION IMPORT i_journalentrytp~post,
      lv_cid     TYPE abp_behv_cid.

    TRY.

        lv_cid =
          to_upper(
            cl_uuid_factory=>create_system_uuid(
            )->create_uuid_x16( )
          ).

      CATCH cx_uuid_error INTO DATA(lx_uuid).

        response->set_status( i_code = 500 ).
        response->set_text( lx_uuid->get_text( ) ).
        RETURN.

    ENDTRY.

    APPEND INITIAL LINE TO lt_je_deep
      ASSIGNING FIELD-SYMBOL(<je_deep>).

    <je_deep>-%cid =
      lv_cid.

    <je_deep>-%param-companycode =
      wa_req-companycode.

    <je_deep>-%param-businesstransactiontype =
      wa_req-businesstransactiontype.

    <je_deep>-%param-accountingdocumenttype =
      wa_req-accountingdocumenttype.

    <je_deep>-%param-documentreferenceid =
      wa_req-documentreferenceid.

    <je_deep>-%param-accountingdocumentheadertext =
      wa_req-accountingdocumentheadertext.

    <je_deep>-%param-createdbyuser =
      lv_user.

    <je_deep>-%param-documentdate =
      wa_req-documentdate.

    <je_deep>-%param-postingdate =
      wa_req-postingdate.

    DATA lt_glitems LIKE <je_deep>-%param-_glitems.
    DATA lt_aritems LIKE <je_deep>-%param-_aritems.

    DATA ls_glitem LIKE LINE OF lt_glitems.
    DATA ls_aritem LIKE LINE OF lt_aritems.

    DATA lv_item TYPE n LENGTH 6 VALUE 0.

    DATA(lv_assignment) =
      COND string(
        WHEN wa_req-documentreferenceid IS NOT INITIAL
        THEN wa_req-documentreferenceid
        WHEN lv_assignment_list IS NOT INITIAL
        THEN lv_assignment_list
        ELSE lv_invoice_list
      ).

    "------------------------------------------------------------
    " Consolidated bank G/L debit
    "------------------------------------------------------------
    CLEAR ls_glitem.

    lv_item = lv_item + 1.

    ls_glitem-glaccountlineitem = lv_item.

    ls_glitem-glaccount =
      |{ wa_req-bankglaccount ALPHA = IN }|.

    ls_glitem-housebank =
      wa_req-housebank.

    ls_glitem-housebankaccount =
      wa_req-housebankaccount.

    ls_glitem-profitcenter =
      lv_profitcenter.

    ls_glitem-documentitemtext =
      COND string(
        WHEN wa_req-accountingdocumentheadertext IS NOT INITIAL
        THEN wa_req-accountingdocumentheadertext
        ELSE 'Bulk Incoming Payment'
      ).

    ls_glitem-assignmentreference =
      COND string(
        WHEN wa_req-documentreferenceid IS NOT INITIAL
        THEN wa_req-documentreferenceid
        ELSE lv_invoice_list
      ).

    APPEND INITIAL LINE TO ls_glitem-_currencyamount
      ASSIGNING FIELD-SYMBOL(<ls_bank_curr>).

    <ls_bank_curr>-currencyrole =
      '00'.

    <ls_bank_curr>-journalentryitemamount =
      lv_total_bank.

    <ls_bank_curr>-currency =
      wa_req-currency.

    APPEND ls_glitem TO lt_glitems.

    "------------------------------------------------------------
    " Consolidated TDS G/L debit
    "------------------------------------------------------------
    CLEAR ls_glitem.

    lv_item = lv_item + 1.

    ls_glitem-glaccountlineitem = lv_item.

    ls_glitem-glaccount =
      |{ wa_req-tdsglaccount ALPHA = IN }|.

    ls_glitem-profitcenter =
      lv_profitcenter.

    ls_glitem-documentitemtext =
      |TDS Receivable - invoices { lv_invoice_list }|.

    ls_glitem-assignmentreference =
      lv_assignment.

    APPEND INITIAL LINE TO ls_glitem-_currencyamount
      ASSIGNING FIELD-SYMBOL(<ls_tds_curr>).

    <ls_tds_curr>-currencyrole =
      '00'.

    <ls_tds_curr>-journalentryitemamount =
      lv_total_tds.

    <ls_tds_curr>-currency =
      wa_req-currency.

    APPEND ls_glitem TO lt_glitems.

    "------------------------------------------------------------
    " Consolidated round-off G/L line (debit/credit per sign)
    "------------------------------------------------------------
    IF lv_total_roundoff <> 0.

      CLEAR ls_glitem.

      lv_item = lv_item + 1.

      ls_glitem-glaccountlineitem = lv_item.

      ls_glitem-glaccount =
        |{ wa_req-roundoffglaccount ALPHA = IN }|.

      ls_glitem-profitcenter =
        lv_profitcenter.

      ls_glitem-documentitemtext =
        |Round Off - invoices { lv_invoice_list }|.

      ls_glitem-assignmentreference =
        lv_assignment.

      APPEND INITIAL LINE TO ls_glitem-_currencyamount
        ASSIGNING FIELD-SYMBOL(<ls_roundoff_curr>).

      <ls_roundoff_curr>-currencyrole =
        '00'.

      <ls_roundoff_curr>-journalentryitemamount =
        lv_total_roundoff.

      <ls_roundoff_curr>-currency =
        wa_req-currency.

      APPEND ls_glitem TO lt_glitems.

    ENDIF.

    "------------------------------------------------------------
    " Consolidated discount G/L debit (GL sent from UI: 70040000)
    "------------------------------------------------------------
    IF lv_total_discount <> 0.

      CLEAR ls_glitem.

      lv_item = lv_item + 1.

      ls_glitem-glaccountlineitem = lv_item.

      ls_glitem-glaccount =
        |{ wa_req-discountglaccount ALPHA = IN }|.

      ls_glitem-profitcenter =
        lv_profitcenter.

      ls_glitem-documentitemtext =
        |Discount - invoices { lv_invoice_list }|.

      ls_glitem-assignmentreference =
        lv_assignment.

      APPEND INITIAL LINE TO ls_glitem-_currencyamount
        ASSIGNING FIELD-SYMBOL(<ls_discount_curr>).

      <ls_discount_curr>-currencyrole =
        '00'.

      <ls_discount_curr>-journalentryitemamount =
        lv_total_discount.

      <ls_discount_curr>-currency =
        wa_req-currency.

      APPEND ls_glitem TO lt_glitems.

    ENDIF.

    "------------------------------------------------------------
    " Consolidated customer credit (always the last line)
    "------------------------------------------------------------
    CLEAR ls_aritem.

    lv_item = lv_item + 1.

    ls_aritem-glaccountlineitem = lv_item.

    ls_aritem-customer =
      lv_customer.

    ls_aritem-documentitemtext =
      |Incoming payment - invoices { lv_invoice_list }|.

    ls_aritem-assignmentreference =
      lv_assignment.

    APPEND INITIAL LINE TO ls_aritem-_currencyamount
      ASSIGNING FIELD-SYMBOL(<ls_customer_curr>).

    <ls_customer_curr>-currencyrole =
      '00'.

    <ls_customer_curr>-journalentryitemamount =
      lv_total_gross * -1.

    <ls_customer_curr>-currency =
      wa_req-currency.

    APPEND ls_aritem TO lt_aritems.

    <je_deep>-%param-_glitems =
      lt_glitems.

    <je_deep>-%param-_aritems =
      lt_aritems.

    TRY.

        MODIFY ENTITIES OF i_journalentrytp
          ENTITY journalentry
          EXECUTE post FROM lt_je_deep
          FAILED   DATA(ls_failed_deep)
          REPORTED DATA(ls_reported_deep)
          MAPPED   DATA(ls_mapped_deep).

      CATCH cx_root INTO DATA(lx_post).

        response->set_status( i_code = 500 ).
        response->set_text( lx_post->get_longtext( ) ).
        RETURN.

    ENDTRY.

    IF ls_failed_deep IS NOT INITIAL.

      CLEAR lv_error_msg.

      LOOP AT ls_reported_deep-journalentry
        ASSIGNING FIELD-SYMBOL(<ls_reported_deep>).

        IF <ls_reported_deep>-%msg IS BOUND.

          DATA(lo_deep_msg) =
            <ls_reported_deep>-%msg.

          lv_msg_text =
            lo_deep_msg->if_message~get_text( ).

          lv_error_msg =
            COND string(
              WHEN lv_error_msg IS INITIAL
              THEN lv_msg_text
              ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }|
            ).

        ENDIF.

      ENDLOOP.

      response->set_status( i_code = 500 ).

      response->set_text(
        COND string(
          WHEN lv_error_msg IS NOT INITIAL
          THEN lv_error_msg
          ELSE 'Journal entry post request failed.'
        )
      ).

      RETURN.

    ENDIF.

    COMMIT ENTITIES BEGIN
      RESPONSE OF i_journalentrytp
      FAILED   DATA(lt_commit_failed)
      REPORTED DATA(lt_commit_reported).

    COMMIT ENTITIES END.

    IF lt_commit_failed IS NOT INITIAL.

      CLEAR lv_error_msg.

      LOOP AT lt_commit_reported-journalentry
        ASSIGNING FIELD-SYMBOL(<ls_commit_reported>).

        IF <ls_commit_reported>-%msg IS BOUND.

          DATA(lo_commit_msg) =
            <ls_commit_reported>-%msg.

          lv_msg_text =
            lo_commit_msg->if_message~get_text( ).

          lv_error_msg =
            COND string(
              WHEN lv_error_msg IS INITIAL
              THEN lv_msg_text
              ELSE |{ lv_error_msg }{ cl_abap_char_utilities=>newline }{ lv_msg_text }|
            ).

        ENDIF.

      ENDLOOP.

      response->set_status( i_code = 500 ).

      response->set_text(
        COND string(
          WHEN lv_error_msg IS NOT INITIAL
          THEN lv_error_msg
          ELSE 'Journal entry commit failed.'
        )
      ).

      RETURN.

    ENDIF.

    "Read the journal entry identifier returned in the commit response.
    LOOP AT lt_commit_reported-journalentry
      ASSIGNING FIELD-SYMBOL(<ls_commit_success>).

      ASSIGN COMPONENT 'ACCOUNTINGDOCUMENT'
        OF STRUCTURE <ls_commit_success>
        TO FIELD-SYMBOL(<lv_docno>).

      IF sy-subrc = 0
         AND <lv_docno> IS ASSIGNED
         AND <lv_docno> IS NOT INITIAL.

        lv_accountingdocument =
          |{ <lv_docno> }|.

      ENDIF.

      ASSIGN COMPONENT 'COMPANYCODE'
        OF STRUCTURE <ls_commit_success>
        TO FIELD-SYMBOL(<lv_bukrs>).

      IF sy-subrc = 0
         AND <lv_bukrs> IS ASSIGNED
         AND <lv_bukrs> IS NOT INITIAL.

        lv_companycode =
          |{ <lv_bukrs> }|.

      ENDIF.

      ASSIGN COMPONENT 'FISCALYEAR'
        OF STRUCTURE <ls_commit_success>
        TO FIELD-SYMBOL(<lv_gjahr>).

      IF sy-subrc = 0
         AND <lv_gjahr> IS ASSIGNED
         AND <lv_gjahr> IS NOT INITIAL.

        lv_fiscalyear =
          |{ <lv_gjahr> }|.

      ENDIF.

      IF <ls_commit_success>-%msg IS BOUND.

        DATA(lo_success_msg) =
          <ls_commit_success>-%msg.

        lv_msg_text =
          lo_success_msg->if_message~get_text( ).

      ENDIF.

    ENDLOOP.

    "Fallback to action MAPPED response if applicable in your release.
    IF lv_accountingdocument IS INITIAL.

      LOOP AT ls_mapped_deep-journalentry
        ASSIGNING FIELD-SYMBOL(<ls_mapped_success>).

        ASSIGN COMPONENT 'ACCOUNTINGDOCUMENT'
          OF STRUCTURE <ls_mapped_success>
          TO FIELD-SYMBOL(<lv_mapped_docno>).

        IF sy-subrc = 0
           AND <lv_mapped_docno> IS ASSIGNED
           AND <lv_mapped_docno> IS NOT INITIAL.

          lv_accountingdocument =
            |{ <lv_mapped_docno> }|.

        ENDIF.

      ENDLOOP.

    ENDIF.

    IF lv_companycode IS INITIAL.
      lv_companycode = wa_req-companycode.
    ENDIF.

    IF lv_fiscalyear IS INITIAL
       AND wa_req-postingdate IS NOT INITIAL.

      lv_fiscalyear =
        wa_req-postingdate(4).

    ENDIF.

    response->set_status( i_code = 201 ).

    IF lv_accountingdocument IS NOT INITIAL.

      response->set_text(
        lv_accountingdocument
      ).

    ELSE.

      response->set_text(
        |Journal Entry posted successfully. | &&
        |Gross={ lv_total_gross }, TDS={ lv_total_tds }, RoundOff={ lv_total_roundoff }, Discount={ lv_total_discount }, Bank={ lv_total_bank }. | &&
        |The document number was not returned in the RAP response.|
      ).

    ENDIF.

  ENDMETHOD.
ENDCLASS.
