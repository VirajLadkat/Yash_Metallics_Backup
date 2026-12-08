CLASS zcx_debit_note_form_error DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    INTERFACES if_t100_message.

    CONSTANTS:
      BEGIN OF invalid_note_type,
        msgid TYPE symsgid VALUE 'ZDEBIT_NOTE_MSG',   "*TODO: create in SE91 if you want proper T100 messages
        msgno TYPE symsgno VALUE '010',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF invalid_note_type,

      BEGIN OF job_open_failed,
        msgid TYPE symsgid VALUE 'ZDEBIT_NOTE_MSG',
        msgno TYPE symsgno VALUE '011',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF job_open_failed,

      BEGIN OF form_not_found,
        msgid TYPE symsgid VALUE 'ZDEBIT_NOTE_MSG',
        msgno TYPE symsgno VALUE '012',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF form_not_found,

      BEGIN OF rendering_failed,
        msgid TYPE symsgid VALUE 'ZDEBIT_NOTE_MSG',
        msgno TYPE symsgno VALUE '013',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF rendering_failed,

      BEGIN OF job_close_failed,
        msgid TYPE symsgid VALUE 'ZDEBIT_NOTE_MSG',
        msgno TYPE symsgno VALUE '014',
        attr1 TYPE scx_attrname VALUE '',
        attr2 TYPE scx_attrname VALUE '',
        attr3 TYPE scx_attrname VALUE '',
        attr4 TYPE scx_attrname VALUE '',
      END OF job_close_failed.

    METHODS constructor
      IMPORTING
        !textid   LIKE if_t100_message=>t100key OPTIONAL
        !previous LIKE previous OPTIONAL.

    METHODS get_text REDEFINITION.

ENDCLASS.



CLASS ZCX_DEBIT_NOTE_FORM_ERROR IMPLEMENTATION.


  METHOD constructor ##ADT_SUPPRESS_GENERATION.

    super->constructor( previous = previous ).

    IF textid IS INITIAL.
      me->if_t100_message~t100key = zcx_debit_note_form_error=>rendering_failed.
    ELSE.
      me->if_t100_message~t100key = textid.
    ENDIF.

  ENDMETHOD.


  METHOD get_text.

    CASE me->if_t100_message~t100key-msgno.
      WHEN zcx_debit_note_form_error=>invalid_note_type-msgno.
        result = 'Invalid note type - expected D (Debit) or C (Credit).'.
      WHEN zcx_debit_note_form_error=>job_open_failed-msgno.
        result = 'Could not open the Adobe Forms print job (FP_JOB_OPEN failed).'.
      WHEN zcx_debit_note_form_error=>form_not_found-msgno.
        result = 'Could not resolve the Adobe Form function module (check the form name is active).'.
      WHEN zcx_debit_note_form_error=>rendering_failed-msgno.
        result = 'PDF rendering failed for one of the selected documents.'.
      WHEN zcx_debit_note_form_error=>job_close_failed-msgno.
        result = 'Could not finalize the Adobe Forms print job (FP_JOB_CLOSE failed).'.
      WHEN OTHERS.
        result = super->get_text( ).
    ENDCASE.

  ENDMETHOD.
ENDCLASS.
