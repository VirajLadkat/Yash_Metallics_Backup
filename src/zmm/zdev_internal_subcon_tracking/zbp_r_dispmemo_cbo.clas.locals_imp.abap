*CLASS lhc_zr_dispmemo_cbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
*    METHODS:
*      get_global_authorizations FOR GLOBAL AUTHORIZATION
*        IMPORTING
*          REQUEST requested_authorizations FOR ZrDispmemoCbo
*        RESULT result,
*      setMemoNo FOR DETERMINE ON SAVE
*        IMPORTING keys FOR ZrDispmemoCbo~setMemoNo.
*ENDCLASS.
*
*CLASS lhc_zr_dispmemo_cbo IMPLEMENTATION.
*
*  METHOD get_global_authorizations.
*  ENDMETHOD.
*
*  METHOD setMemoNo.
*
*    " read the memos being saved
*    READ ENTITIES OF zr_dispmemo_cbo IN LOCAL MODE
*      ENTITY ZrDispmemoCbo
*        FIELDS ( MenoNo )
*        WITH CORRESPONDING #( keys )
*      RESULT DATA(lt_memo).
*
*    " only memos without a number yet
*    DELETE lt_memo WHERE MenoNo IS NOT INITIAL.
*    CHECK lt_memo IS NOT INITIAL.
*
*    LOOP AT lt_memo ASSIGNING FIELD-SYMBOL(<ls_memo>).
*
*      TRY.
*          cl_numberrange_runtime=>number_get(
*            EXPORTING
*              nr_range_nr = '01'              " <- your interval
*              object      = 'ZNR_INSUB'    " <- your number range object
*              quantity    = 1
*            IMPORTING
*              number      = DATA(lv_number)
*              returncode  = DATA(lv_rc) ).
*
*        CATCH cx_number_ranges INTO DATA(lx_nr).
*          APPEND VALUE #( %tky = <ls_memo>-%tky
*                          %msg = new_message_with_text(
*                                   severity = if_abap_behv_message=>severity-error
*                                   text     = |Memo number: { lx_nr->get_text( ) }| ) )
*            TO reported-zrdispmemocbo.
*          CONTINUE.
*      ENDTRY.
*
*      MODIFY ENTITIES OF zr_dispmemo_cbo IN LOCAL MODE
*        ENTITY ZrDispmemoCbo
*          UPDATE FIELDS ( MenoNo )
*          WITH VALUE #( ( %tky   = <ls_memo>-%tky
*                          MenoNo = CONV #( lv_number ) ) ).
*
*    ENDLOOP.
*
*  ENDMETHOD.
*
*ENDCLASS.
"======================================================================
" Handler: authorization
"======================================================================
CLASS lhc_zr_dispmemo_cbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ZrDispmemoCbo RESULT result.
          METHODS setMemoNo FOR DETERMINE ON SAVE
      IMPORTING keys FOR ZrDispmemoCbo~setMemoNo.
ENDCLASS.

CLASS lhc_zr_dispmemo_cbo IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD setMemoNo.
  ENDMETHOD.
ENDCLASS.

"======================================================================
" Saver: header saved by us -> fiscal-year memo number in the SAVE phase (gapless)
"======================================================================
CLASS lsc_zr_dispmemo_cbo DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.

CLASS lsc_zr_dispmemo_cbo IMPLEMENTATION.

  METHOD save_modified.

    DATA: ls_db  TYPE zdt_dispmemo_cbo,
          lv_fy  TYPE n LENGTH 4,
          lv_seq TYPE i.

    "---------------- CREATE: fiscal-year memo number + insert ----------------
    LOOP AT create-zrdispmemocbo INTO DATA(ls_create).

      ls_db = CORRESPONDING #( ls_create MAPPING FROM ENTITY ).

      IF ls_db-meno_no IS INITIAL.

        " fiscal year April-March from memo date: 21.10.2026 -> 2026, 15.03.2027 -> 2026
        DATA(lv_date) = COND d( WHEN ls_db-memo_date IS INITIAL
                                THEN cl_abap_context_info=>get_system_date( )
                                ELSE ls_db-memo_date ).
        lv_fy = COND i( WHEN lv_date+4(2) >= '04'
                        THEN CONV i( lv_date(4) )
                        ELSE CONV i( lv_date(4) ) - 1 ).

        " counter +1 for this fiscal year (row lock held until commit -> no duplicates)
        UPDATE zdt_dispmemo_nr SET last_no = last_no + 1 WHERE fiscal_year = @lv_fy.
        IF sy-subrc <> 0.
          " first memo of a new fiscal year -> create the counter row automatically
          INSERT zdt_dispmemo_nr FROM @( VALUE zdt_dispmemo_nr( fiscal_year = lv_fy last_no = 1 ) ).
          IF sy-subrc <> 0.
            " another user created it at the same moment -> just count up
            UPDATE zdt_dispmemo_nr SET last_no = last_no + 1 WHERE fiscal_year = @lv_fy.
          ENDIF.
        ENDIF.

        SELECT SINGLE last_no FROM zdt_dispmemo_nr
          WHERE fiscal_year = @lv_fy
          INTO @lv_seq.

        " 2627-000001
        DATA(lv_fyi) = CONV i( lv_fy ).
        ls_db-meno_no = |{ lv_fyi MOD 100 WIDTH = 2 ALIGN = RIGHT PAD = '0' }| &&
                        |{ ( lv_fyi + 1 ) MOD 100 WIDTH = 2 ALIGN = RIGHT PAD = '0' }| &&
                        |-{ lv_seq WIDTH = 6 ALIGN = RIGHT PAD = '0' }|.
      ENDIF.

      INSERT zdt_dispmemo_cbo FROM @ls_db.

    ENDLOOP.

    "---------------- UPDATE: only the changed fields ----------------
    LOOP AT update-zrdispmemocbo INTO DATA(ls_update).

      SELECT SINGLE * FROM zdt_dispmemo_cbo
        WHERE men_uuid = @ls_update-MenUUID
        INTO @ls_db.

      IF sy-subrc = 0.
        ls_db = CORRESPONDING #( BASE ( ls_db ) ls_update MAPPING FROM ENTITY USING CONTROL ).
        UPDATE zdt_dispmemo_cbo FROM @ls_db.
      ENDIF.

    ENDLOOP.

    "---------------- DELETE ----------------
    LOOP AT delete-zrdispmemocbo INTO DATA(ls_delete).
      DELETE FROM zdt_dispmemo_cbo WHERE men_uuid = @ls_delete-MenUUID.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
