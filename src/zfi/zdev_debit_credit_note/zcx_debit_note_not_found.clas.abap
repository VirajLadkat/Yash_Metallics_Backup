CLASS zcx_debit_note_not_found DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_t100_message.

    CONSTANTS:
      BEGIN OF document_not_found,
        msgid TYPE symsgid VALUE 'ZDEBIT_NOTE_MSG',   "*TODO: create in SE91 if you want proper T100 messages
        msgno TYPE symsgno VALUE '001',
        attr1 TYPE SCX_ATTRNAME VALUE 'ACCOUNTING_DOCUMENT',
        attr2 TYPE SCX_ATTRNAME VALUE 'FISCAL_YEAR',
        attr3 TYPE SCX_ATTRNAME VALUE 'COMPANY_CODE',
        attr4 TYPE SCX_ATTRNAME VALUE '',
      END OF document_not_found.

    DATA company_code        TYPE bukrs.
    DATA accounting_document TYPE belnr_d.
    DATA fiscal_year         TYPE gjahr.

    METHODS constructor
      IMPORTING
        !textid              LIKE if_t100_message=>t100key OPTIONAL
        !previous            LIKE previous OPTIONAL
        !company_code        TYPE bukrs    OPTIONAL
        !accounting_document  TYPE belnr_d OPTIONAL
        !fiscal_year         TYPE gjahr    OPTIONAL.

    METHODS get_text REDEFINITION.

ENDCLASS.



CLASS ZCX_DEBIT_NOTE_NOT_FOUND IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).

    IF textid IS INITIAL.
      me->if_t100_message~t100key = zcx_debit_note_not_found=>document_not_found.
    ELSE.
      me->if_t100_message~t100key = textid.
    ENDIF.

    me->company_code        = company_code.
    me->accounting_document = accounting_document.
    me->fiscal_year         = fiscal_year.

  ENDMETHOD.


  METHOD get_text.

    IF me->accounting_document IS NOT INITIAL OR me->company_code IS NOT INITIAL.
      result = |Document { me->accounting_document } / { me->fiscal_year } | &&
               |(Company Code { me->company_code }) was not found.|.
    ELSE.
      result = super->get_text( ).
    ENDIF.

  ENDMETHOD.
ENDCLASS.
