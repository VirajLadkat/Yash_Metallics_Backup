*CLASS zcl_issue_as_loan DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension.
*    INTERFACES if_oo_adt_classrun.
*
*    METHODS load_from_data
*      IMPORTING
*        VALUE(iv_materialdocument) TYPE zr_materialissueslip-materialdocument
*      EXPORTING
*        ev_errortext               TYPE string
*      RETURNING
*        VALUE(rv_formdata)         TYPE string.
*
*  PROTECTED SECTION.
*
*  PRIVATE SECTION.
*
*    TYPES: BEGIN OF ty_company,
*             plant           TYPE werks_d,
*             company_code    TYPE bukrs,
*             company_name    TYPE string,
*             company_address TYPE string,
*             company_gstin   TYPE string,
*             company_pan     TYPE string,
*             company_email   TYPE string,
*             form_code       TYPE string,
*             logo_base64     TYPE string,
*           END OF ty_company.
*
*    METHODS get_company_data
*      IMPORTING
*        iv_plant       TYPE werks_d
*      RETURNING
*        VALUE(rs_data) TYPE ty_company.
*
*    METHODS get_form_name
*      IMPORTING
*        iv_movement_type    TYPE bwart
*      RETURNING
*        VALUE(rv_form_name) TYPE string.
*
*ENDCLASS.
*
*
*
*CLASS zcl_issue_as_loan IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA lv_materialdocument TYPE zr_materialissueslip-materialdocument.
*
*    DATA(lt_request) = request->get_form_fields( ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Origin'
*      i_value = '*' ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Credentials'
*      i_value = 'true' ).
*
*    lv_materialdocument =
*      VALUE #( lt_request[ name = 'materialdocument' ]-value OPTIONAL ).
*
*    CALL METHOD load_from_data
*      EXPORTING
*        iv_materialdocument = lv_materialdocument
*      IMPORTING
*        ev_errortext        = DATA(lv_errortext)
*      RECEIVING
*        rv_formdata         = DATA(lv_form_data).
*
*    IF lv_form_data IS INITIAL.
*
*      response->set_status(
*        i_code   = 400
*        i_reason = COND #( WHEN lv_errortext IS NOT INITIAL
*                            THEN lv_errortext
*                            ELSE 'Document Not Found' ) ).
*
*      RETURN.
*
*    ENDIF.
*
*    response->set_text( lv_form_data ).
*
*  ENDMETHOD.
*
*
*  METHOD if_oo_adt_classrun~main.
**
**    DATA(lv_form_data) =
**      load_from_data(
**        EXPORTING
**          iv_materialdocument = '4900000123'
**        IMPORTING
**          ev_errortext        = DATA(lv_errortext) ).
*
**    IF lv_form_data IS INITIAL.
**      out->write( |Failed: { lv_errortext }| ).
**    ELSE.
**      out->write( |Success, PDF length: { strlen( lv_form_data ) }| ).
**    ENDIF.
*
*  ENDMETHOD.
*
*
*  METHOD get_company_data.
*
*    SELECT SINGLE plant, company_code, company_name, company_address,
*                   company_gstin, company_pan, company_email,form_code, logo_base64
*      FROM zdt_logo_address
*      WHERE plant = @iv_plant
*      INTO CORRESPONDING FIELDS OF @rs_data.
*
*  ENDMETHOD.
*
*
*  METHOD get_form_name.
*
*    CASE iv_movement_type.
*      WHEN '941'.
*        rv_form_name = 'ISSUE_AS_LOAN'.
*      WHEN '945'.
*        rv_form_name = 'LOAN_RETURN'.
*      WHEN '911'.
*        rv_form_name = 'NON_RETURN_ISSUE'.
*      WHEN '943'.
*        rv_form_name = 'ISSUE_FOR_REPAIR'.
*      WHEN OTHERS.
*        CLEAR rv_form_name.
*    ENDCASE.
*
*  ENDMETHOD.
*
*
*  METHOD load_from_data.
*
*    DATA:
*      lv_xml      TYPE string,
*      lv_rows_xml TYPE string,
*      lv_address  TYPE string,
*      lv_total    TYPE p LENGTH 16 DECIMALS 2,
*      lv_srno     TYPE i VALUE 0.
*
*    CLEAR ev_errortext.
*
*    SELECT *
*      FROM zr_materialissueslip
*      WHERE materialdocument = @iv_materialdocument
*      ORDER BY materialdocumentitem  """Added 14.10.2026
*      INTO TABLE @DATA(lt_data).
*
*    IF lt_data IS INITIAL.
*      ev_errortext =
*        |Material document { iv_materialdocument } not found, or | &&
*        |movement type not supported (only 941, 945, 911).|.
*      RETURN.
*    ENDIF.
*
*    READ TABLE lt_data INTO DATA(ls_header) INDEX 1.
*
**--------------------------------------------------------------------*
** Get company/plant master data (name, address, GST, PAN, logo)
**--------------------------------------------------------------------*
*    DATA(ls_company) = get_company_data( ls_header-plant ).
*
*    IF ls_company IS INITIAL.
*      ev_errortext =
*        |No company master data found for plant { ls_header-plant }.|.
*      RETURN.
*    ENDIF.
*
**--------------------------------------------------------------------*
** Determine which Adobe form template to use based on movement type
**--------------------------------------------------------------------*
*    DATA(lv_form_name) = get_form_name( ls_header-goodsmovementtype ).
*
*    IF lv_form_name IS INITIAL.
*      ev_errortext =
*        |Movement type { ls_header-goodsmovementtype } is not mapped to a form.|.
*      RETURN.
*    ENDIF.
*
**--------------------------------------------------------------------*
** Build Consignee Address  (unchanged)
**--------------------------------------------------------------------*
*    lv_address = ``.
*
*    IF ls_header-building IS NOT INITIAL.
*      lv_address = lv_address && |{ ls_header-building }, |.
*    ENDIF.
*
*    IF ls_header-streetname IS NOT INITIAL.
*      lv_address = lv_address && |{ ls_header-streetname } |.
*    ENDIF.
*
*    IF ls_header-cityname IS NOT INITIAL.
*      lv_address = lv_address && |{ ls_header-cityname }\n|.
*    ENDIF.
*
*    IF ls_header-postalcode IS NOT INITIAL.
*      lv_address = lv_address && |{ ls_header-postalcode } |.
*    ENDIF.
*
*    IF ls_header-region IS NOT INITIAL.
*      lv_address = lv_address && |{ ls_header-region } |.
*    ENDIF.
*
*    IF ls_header-country IS NOT INITIAL.
*      lv_address = lv_address && |{ ls_header-country }|.
*    ENDIF.
*
**--------------------------------------------------------------------*
** Build Line Items XML  (unchanged)
**--------------------------------------------------------------------*
*    LOOP AT lt_data INTO DATA(ls_item).
*
*      lv_srno += 1.
*
*      lv_total =
*        lv_total +
*        ls_item-gdsmvtextamtincocodecrcy.
*
*      lv_rows_xml = lv_rows_xml &&
*
*        |<Row2>| &&
*        |<SrNo>{ lv_srno }</SrNo>| &&
*        |<Particulars>{ ls_item-productname }</Particulars>| &&
*        |<Unit>{ ls_item-materialbaseunit }</Unit>| &&
*        |<Rate>{ ls_item-inventoryprice }</Rate>| &&
*        |<OkQty>{ ls_item-quantityinbaseunit }</OkQty>| &&
*        |<UsedQty>0</UsedQty>| &&
*        |<Value>{ ls_item-gdsmvtextamtincocodecrcy }</Value>| &&
*        |</Row2>|.
*
*    ENDLOOP.
*
**--------------------------------------------------------------------*
** Document date in DD-MM-YYYY
**--------------------------------------------------------------------*
*    DATA(lv_docdate) = COND string(
*      WHEN ls_header-documentdate IS NOT INITIAL
*      THEN |{ ls_header-documentdate+6(2) }-{ ls_header-documentdate+4(2) }-{ ls_header-documentdate(4) }| ).
*
**--------------------------------------------------------------------*
** XML  (identical structure/tags for all 3 forms - only the template
** name changes, since Loan_Repair_Return_NEW.xdp and
** Non_Return_Issue_NEW.xdp share the same XSD schema)
**--------------------------------------------------------------------*
*    lv_xml =
*
*      |<form1>| &&
*
**--------------------------------------------------------------------*
** Subform1 - dynamic, driven by plant on the material document
**--------------------------------------------------------------------*
*      |<Subform1>| &&
*      |<CompanyLogo>{ ls_company-logo_base64 }</CompanyLogo>| &&
*      |<CompanyName>{ ls_company-company_name }</CompanyName>| &&
*      |<CompanyAddress>{ ls_company-company_address }</CompanyAddress>| &&
*      |<CompanyPhone></CompanyPhone>| &&
*      |<CompanyEmail>{ ls_company-company_email }</CompanyEmail>| &&
*      |<DocumentTitle>ISSUE AS LOAN</DocumentTitle>| &&
*      |</Subform1>| &&
*
**--------------------------------------------------------------------*
** Subform2  (unchanged)
**--------------------------------------------------------------------*
*      |<Subform2>| &&
*      |<ConsigneeName>{ ls_header-suppliername }</ConsigneeName>| &&
*      |<ConsigneeAddress>{ lv_address }</ConsigneeAddress>| &&
*      |<ConsigneeGSTIN>{ ls_header-taxnumber3 }</ConsigneeGSTIN>| &&
*      |<ConsigneeState>{ ls_header-region }</ConsigneeState>| &&
*      |<DocNo>{ ls_header-materialdocument }</DocNo>| &&
*      |<DocDate>{ lv_docdate }</DocDate>| &&
*      |<RefNo>{ ls_header-referencedocument }</RefNo>| &&
*      |<VehicleNo>{ ls_header-YY1_VehiclesNoVehNo_MMI }</VehicleNo>| &&
**      |<VehicleNo>{ ls_header-materialdocumentheadertext }</VehicleNo>| &&
*      |</Subform2>| &&
*
**--------------------------------------------------------------------*
** Subform3  (unchanged)
**--------------------------------------------------------------------*
*      |<Subform3>| &&
*      |<Table1>| &&
*
*      lv_rows_xml &&
*
*      |<Row3>| &&
*      |<SubTotal>{ lv_total }</SubTotal>| &&
*      |<CGSTPercent></CGSTPercent>| &&
*      |<CGSTAmount></CGSTAmount>| &&
*      |<SGSTPercent></SGSTPercent>| &&
*      |<SGSTAmount></SGSTAmount>| &&
*      |<GrandTotal>{ lv_total }</GrandTotal>| &&
*      |</Row3>| &&
*
*      |</Table1>| &&
*      |<Remarks></Remarks>| &&
*      |</Subform3>| &&
*
**--------------------------------------------------------------------*
** Subform5 - plant-based GSTIN
**--------------------------------------------------------------------*
*      |<Subform5>| &&
*      |<CompanyGSTIN>{ ls_company-company_gstin }</CompanyGSTIN>| &&
*      |<JurisdictionNote>Subject to Kolhapur Jurisdiction</JurisdictionNote>| &&
*      |<ReceivedBy></ReceivedBy>| &&
*      |<PreparedBy></PreparedBy>| &&
*      |<AuthorisedSignature></AuthorisedSignature>| &&
*      |<FormCode>{ ls_company-form_code }</FormCode>| &&
*      |</Subform5>| &&
*
*      |</form1>|.
*
*
*    TRY.
*
*        zcl_adobe_generate=>generate_pdf(
*          EXPORTING
*            iv_form_name = lv_form_name
*            iv_xml       = lv_xml
*
*        IMPORTING
*         ev_pdf_base64 = DATA(lv_form_data)
*         ev_pdf_error = DATA(lv_form_error)
*         ev_status  = DATA(lv_form_status)
*         ).
*
*        IF lv_form_status NE 'E' .
*          rv_formdata = lv_form_data .
*        ELSE.
*          ev_errortext = lv_form_error .
*        ENDIF.
*
*      CATCH cx_root INTO DATA(lx_root).
*
*        DATA(lv_error) =
*          cl_message_helper=>get_latest_t100_exception(
*            lx_root )->if_message~get_longtext( ).
*
*        ev_errortext = lv_error.
*        CLEAR rv_formdata.
*
*    ENDTRY.
*
*  ENDMETHOD.
*ENDCLASS.

CLASS zcl_issue_as_loan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_http_service_extension.
    INTERFACES if_oo_adt_classrun.

    METHODS load_from_data
      IMPORTING
        VALUE(iv_materialdocument) TYPE zr_materialissueslip-materialdocument
      EXPORTING
        ev_errortext               TYPE string
      RETURNING
        VALUE(rv_formdata)         TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES: BEGIN OF ty_company,
             plant           TYPE werks_d,
             company_code    TYPE bukrs,
             company_name    TYPE string,
             company_address TYPE string,
             company_gstin   TYPE string,
             company_pan     TYPE string,
             company_email   TYPE string,
             form_code       TYPE string,
             logo_base64     TYPE string,
           END OF ty_company.

    METHODS get_company_data
      IMPORTING
        iv_plant       TYPE werks_d
      RETURNING
        VALUE(rs_data) TYPE ty_company.

    METHODS get_form_name
      IMPORTING
        iv_movement_type    TYPE bwart
      RETURNING
        VALUE(rv_form_name) TYPE string.

ENDCLASS.



CLASS ZCL_ISSUE_AS_LOAN IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA lv_materialdocument TYPE zr_materialissueslip-materialdocument.

    DATA(lt_request) = request->get_form_fields( ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    lv_materialdocument =
      VALUE #( lt_request[ name = 'materialdocument' ]-value OPTIONAL ).

    CALL METHOD load_from_data
      EXPORTING
        iv_materialdocument = lv_materialdocument
      IMPORTING
        ev_errortext        = DATA(lv_errortext)
      RECEIVING
        rv_formdata         = DATA(lv_form_data).

    IF lv_form_data IS INITIAL.

      response->set_status(
        i_code   = 400
        i_reason = COND #( WHEN lv_errortext IS NOT INITIAL
                            THEN lv_errortext
                            ELSE 'Document Not Found' ) ).

      RETURN.

    ENDIF.

    response->set_text( lv_form_data ).

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
*
*    DATA(lv_form_data) =
*      load_from_data(
*        EXPORTING
*          iv_materialdocument = '4900000123'
*        IMPORTING
*          ev_errortext        = DATA(lv_errortext) ).

*    IF lv_form_data IS INITIAL.
*      out->write( |Failed: { lv_errortext }| ).
*    ELSE.
*      out->write( |Success, PDF length: { strlen( lv_form_data ) }| ).
*    ENDIF.

  ENDMETHOD.


  METHOD get_company_data.

    SELECT SINGLE plant, company_code, company_name, company_address,
                   company_gstin, company_pan, company_email,form_code, logo_base64
      FROM zdt_logo_address
      WHERE plant = @iv_plant
      INTO CORRESPONDING FIELDS OF @rs_data.

  ENDMETHOD.


  METHOD get_form_name.

    CASE iv_movement_type.
      WHEN '941'.
        rv_form_name = 'ISSUE_AS_LOAN'.
*      WHEN '945'.
       When '952'.
        rv_form_name = 'LOAN_RETURN'.
      WHEN '911'.
        rv_form_name = 'NON_RETURN_ISSUE'.
      WHEN '943'.
        rv_form_name = 'ISSUE_FOR_REPAIR'.
      WHEN OTHERS.
        CLEAR rv_form_name.
    ENDCASE.

  ENDMETHOD.


  METHOD load_from_data.

    DATA:
      lv_xml      TYPE string,
      lv_rows_xml TYPE string,
      lv_address  TYPE string,
      lv_total    TYPE p LENGTH 16 DECIMALS 2,
      lv_value    TYPE p LENGTH 16 DECIMALS 2,
      lv_srno     TYPE i VALUE 0.

    CLEAR ev_errortext.

    SELECT *
      FROM zr_materialissueslip
      WHERE materialdocument = @iv_materialdocument
      ORDER BY materialdocumentitem
      INTO TABLE @DATA(lt_data).

    IF lt_data IS INITIAL.
      ev_errortext =
        |Material document { iv_materialdocument } not found, or | &&
        |movement type not supported (only 941, 943, 945, 911).|.
      RETURN.
    ENDIF.

    READ TABLE lt_data INTO DATA(ls_header) INDEX 1.

*--------------------------------------------------------------------*
* Get company/plant master data (name, address, GST, PAN, logo)
*--------------------------------------------------------------------*
    DATA(ls_company) = get_company_data( ls_header-plant ).

    IF ls_company IS INITIAL.
      ev_errortext =
        |No company master data found for plant { ls_header-plant }.|.
      RETURN.
    ENDIF.

*--------------------------------------------------------------------*
* Determine which Adobe form template to use based on movement type
*--------------------------------------------------------------------*
    DATA(lv_form_name) = get_form_name( ls_header-goodsmovementtype ).

    IF lv_form_name IS INITIAL.
      ev_errortext =
        |Movement type { ls_header-goodsmovementtype } is not mapped to a form.|.
      RETURN.
    ENDIF.

*--------------------------------------------------------------------*
* Build Consignee Address  (unchanged)
*--------------------------------------------------------------------*
    lv_address = ``.

    IF ls_header-building IS NOT INITIAL.
      lv_address = lv_address && |{ ls_header-building }, |.
    ENDIF.

    IF ls_header-streetname IS NOT INITIAL.
      lv_address = lv_address && |{ ls_header-streetname } |.
    ENDIF.

    IF ls_header-cityname IS NOT INITIAL.
      lv_address = lv_address && |{ ls_header-cityname }\n|.
    ENDIF.

    IF ls_header-postalcode IS NOT INITIAL.
      lv_address = lv_address && |{ ls_header-postalcode } |.
    ENDIF.

    IF ls_header-region IS NOT INITIAL.
      lv_address = lv_address && |{ ls_header-region } |.
    ENDIF.

    IF ls_header-country IS NOT INITIAL.
      lv_address = lv_address && |{ ls_header-country }|.
    ENDIF.

*--------------------------------------------------------------------*
* Build Line Items XML  (unchanged)
*--------------------------------------------------------------------*
    LOOP AT lt_data INTO DATA(ls_item).

      lv_srno += 1.

*     Line value = Rate x Qty (GdsMvtExtAmtInCoCodeCrcy is 0 for 941/943/945/911)
      lv_value = ls_item-inventoryprice * ls_item-quantityinbaseunit.
      lv_total = lv_total + lv_value.

      lv_rows_xml = lv_rows_xml &&

        |<Row2>| &&
        |<SrNo>{ lv_srno }</SrNo>| &&
        |<Particulars>{ ls_item-productname }</Particulars>| &&
        |<Unit>{ ls_item-materialbaseunit }</Unit>| &&
        |<Rate>{ ls_item-inventoryprice }</Rate>| &&
        |<OkQty>{ ls_item-quantityinbaseunit }</OkQty>| &&
        |<UsedQty>0</UsedQty>| &&
        |<Value>{ lv_value }</Value>| &&
        |</Row2>|.

    ENDLOOP.

*--------------------------------------------------------------------*
* Document date in DD-MM-YYYY
*--------------------------------------------------------------------*
    DATA(lv_docdate) = COND string(
      WHEN ls_header-documentdate IS NOT INITIAL
      THEN |{ ls_header-documentdate+6(2) }-{ ls_header-documentdate+4(2) }-{ ls_header-documentdate(4) }| ).

*--------------------------------------------------------------------*
* XML  (identical structure/tags for all 3 forms - only the template
* name changes, since Loan_Repair_Return_NEW.xdp and
* Non_Return_Issue_NEW.xdp share the same XSD schema)
*--------------------------------------------------------------------*
    lv_xml =

      |<form1>| &&

*--------------------------------------------------------------------*
* Subform1 - dynamic, driven by plant on the material document
*--------------------------------------------------------------------*
      |<Subform1>| &&
      |<CompanyLogo>{ ls_company-logo_base64 }</CompanyLogo>| &&
      |<CompanyName>{ ls_company-company_name }</CompanyName>| &&
      |<CompanyAddress>{ ls_company-company_address }</CompanyAddress>| &&
      |<CompanyPhone></CompanyPhone>| &&
      |<CompanyEmail>{ ls_company-company_email }</CompanyEmail>| &&
      |<DocumentTitle>ISSUE AS LOAN</DocumentTitle>| &&
      |</Subform1>| &&

*--------------------------------------------------------------------*
* Subform2  (unchanged)
*--------------------------------------------------------------------*
      |<Subform2>| &&
      |<ConsigneeName>{ ls_header-suppliername }</ConsigneeName>| &&
      |<ConsigneeAddress>{ lv_address }</ConsigneeAddress>| &&
      |<ConsigneeGSTIN>{ ls_header-taxnumber3 }</ConsigneeGSTIN>| &&
      |<ConsigneeState>{ ls_header-region }</ConsigneeState>| &&
      |<DocNo>{ ls_header-materialdocument }</DocNo>| &&
      |<DocDate>{ lv_docdate }</DocDate>| &&
      |<RefNo>{ ls_header-referencedocument }</RefNo>| &&
      |<VehicleNo>{ ls_header-YY1_VehiclesNoVehNo_MMI }</VehicleNo>| &&
*      |<VehicleNo>{ ls_header-materialdocumentheadertext }</VehicleNo>| &&
      |</Subform2>| &&

*--------------------------------------------------------------------*
* Subform3  (unchanged)
*--------------------------------------------------------------------*
      |<Subform3>| &&
      |<Table1>| &&

      lv_rows_xml &&

      |<Row3>| &&
      |<SubTotal>{ lv_total }</SubTotal>| &&
      |<CGSTPercent></CGSTPercent>| &&
      |<CGSTAmount></CGSTAmount>| &&
      |<SGSTPercent></SGSTPercent>| &&
      |<SGSTAmount></SGSTAmount>| &&
      |<GrandTotal>{ lv_total }</GrandTotal>| &&
      |</Row3>| &&

      |</Table1>| &&
      |<Remarks></Remarks>| &&
      |</Subform3>| &&

*--------------------------------------------------------------------*
* Subform5 - plant-based GSTIN
*--------------------------------------------------------------------*
      |<Subform5>| &&
      |<CompanyGSTIN>{ ls_company-company_gstin }</CompanyGSTIN>| &&
      |<JurisdictionNote>Subject to Kolhapur Jurisdiction</JurisdictionNote>| &&
      |<ReceivedBy></ReceivedBy>| &&
      |<PreparedBy></PreparedBy>| &&
      |<AuthorisedSignature></AuthorisedSignature>| &&
      |<FormCode>{ ls_company-form_code }</FormCode>| &&
      |</Subform5>| &&

      |</form1>|.


    TRY.

        zcl_adobe_generate=>generate_pdf(
          EXPORTING
            iv_form_name = lv_form_name
            iv_xml       = lv_xml

        IMPORTING
         ev_pdf_base64 = DATA(lv_form_data)
         ev_pdf_error = DATA(lv_form_error)
         ev_status  = DATA(lv_form_status)
         ).

        IF lv_form_status NE 'E' .
          rv_formdata = lv_form_data .
        ELSE.
          ev_errortext = lv_form_error .
        ENDIF.

      CATCH cx_root INTO DATA(lx_root).

        DATA(lv_error) =
          cl_message_helper=>get_latest_t100_exception(
            lx_root )->if_message~get_longtext( ).

        ev_errortext = lv_error.
        CLEAR rv_formdata.

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
