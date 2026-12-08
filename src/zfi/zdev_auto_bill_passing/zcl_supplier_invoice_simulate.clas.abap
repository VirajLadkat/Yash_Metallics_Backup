CLASS zcl_supplier_invoice_simulate DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SUPPLIER_INVOICE_SIMULATE IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA ls_invoice TYPE STRUCTURE FOR FUNCTION IMPORT i_supplierinvoicetp~simulate.
    DATA lt_invoice TYPE TABLE FOR FUNCTION IMPORT i_supplierinvoicetp~simulate.
    DATA lo_message TYPE REF TO if_message.


    DATA: ls_poitem LIKE LINE OF ls_invoice-%param-_itemswithporeference,
          lt_poitem LIKE TABLE OF ls_poitem.

    DATA: ls_tax LIKE LINE OF ls_invoice-%param-_taxes,
          lt_tax LIKE TABLE OF ls_tax.

    ls_poitem-supplierinvoiceitem = '1'.
    ls_poitem-purchaseorder = '4500000068'.
    ls_poitem-purchaseorderitem = '10'.
    ls_poitem-documentcurrency = 'INR'.
    ls_poitem-supplierinvoiceitemamount = '410.00'.

    ls_poitem-quantityinpurchaseorderunit = '10'.
    ls_poitem-purchaseorderquantityunit = 'KG'.

    ls_poitem-referencedocument = '5000000323'.
    ls_poitem-referencedocumentfiscalyear = '2026'.
    ls_poitem-referencedocumentitem = '1'.
    ls_poitem-taxcode = 'AA'.

    INSERT ls_poitem INTO TABLE lt_poitem.

    ls_tax-taxcode = 'AA'.
    ls_tax-documentcurrency = 'INR'.
    ls_tax-taxamountindoccry = '73.80'.

    INSERT ls_tax INTO TABLE lt_tax.

    ls_invoice-%param-companycode = '1000'.
    ls_invoice-%param-documentdate = '20260725'.
    ls_invoice-%param-postingdate = '20260725'.

    ls_invoice-%param-supplierinvoiceidbyinvcgparty = 'MIRO-1'.
    ls_invoice-%param-invoicingparty = '0001000010'.

    ls_invoice-%param-documentcurrency = 'INR'.
    ls_invoice-%param-invoicegrossamount = '483.80'.

*    ls_invoice-%param-taxiscalculatedautomatically = abap_true.
    ls_invoice-%param-taxdeterminationdate = '20260725'.
    ls_invoice-%param-paymentterms = '0001'.

    ls_invoice-%param-_itemswithporeference = lt_poitem.
    ls_invoice-%param-_taxes = lt_tax.


    INSERT ls_invoice INTO TABLE lt_invoice.

    READ ENTITIES OF i_supplierinvoicetp
        ENTITY supplierinvoice
        EXECUTE simulate FROM lt_invoice
        RESULT DATA(ls_result)
        FAILED DATA(ls_failed)
        REPORTED DATA(ls_reported).


    LOOP AT ls_result ASSIGNING FIELD-SYMBOL(<fs_result>).

      IF <fs_result>-%param-supplierinvoiceissimulated = abap_true.
        out->write( ls_result ).
      ENDIF.

    ENDLOOP.

    LOOP AT ls_reported-supplierinvoice ASSIGNING FIELD-SYMBOL(<ls_supplier_inv>).
      CLEAR lo_message.
      " Read messages
      lo_message = <ls_supplier_inv>-%msg.
      DATA(lv_string) = lo_message->get_text( ).
      out->write( lv_string ).
    ENDLOOP.


    IF sy-sysid = 'HM0'.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
