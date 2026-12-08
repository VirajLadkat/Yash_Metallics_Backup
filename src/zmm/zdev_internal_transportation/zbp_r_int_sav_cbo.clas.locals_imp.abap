"======================================================================
" Handler: authorization + duplicate validation
"======================================================================
CLASS lhc_ZrIntSavCbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR ZrIntSavCbo RESULT result.

    METHODS validateDuplicate FOR VALIDATE ON SAVE
      IMPORTING keys FOR ZrIntSavCbo~validateDuplicate.

ENDCLASS.

CLASS lhc_ZrIntSavCbo IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD validateDuplicate.

    READ ENTITIES OF zr_int_sav_cbo IN LOCAL MODE
      ENTITY ZrIntSavCbo
        FIELDS ( DocIndicator DocumentNo DocumentYear DocumentItem )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_transport).

    LOOP AT lt_transport ASSIGNING FIELD-SYMBOL(<ls>).

      SELECT SINGLE transport_doc_no
        FROM zdt_int_sav_cbo
        WHERE doc_indicator     = @<ls>-DocIndicator
          AND document_no       = @<ls>-DocumentNo
          AND Document_year     = @<ls>-DocumentYear
          AND document_item     = @<ls>-DocumentItem
          AND uuid             <> @<ls>-UUID
        INTO @DATA(lv_existing).

      IF sy-subrc = 0.
        APPEND VALUE #( %tky = <ls>-%tky ) TO failed-zrintsavcbo.
        APPEND VALUE #( %tky = <ls>-%tky
                        %msg = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = |Line already saved as Transport Doc { CONV i( lv_existing ) }| ) )
          TO reported-zrintsavcbo.
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.

"======================================================================
" Saver: draws ZNR_INTRAN number and writes the table (save phase)
"======================================================================
CLASS lsc_ZR_INT_SAV_CBO DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.

CLASS lsc_ZR_INT_SAV_CBO IMPLEMENTATION.

  METHOD save_modified.

    DATA ls_db TYPE zdt_int_sav_cbo.

    "---------------- CREATE: number + creation date + insert ----------------
    IF create-zrintsavcbo IS NOT INITIAL.

      DATA(lv_today) = cl_abap_context_info=>get_system_date( ).

      LOOP AT create-zrintsavcbo INTO DATA(ls_create).

        ls_db = CORRESPONDING #( ls_create MAPPING FROM ENTITY ).
        " store document numbers like SAP does (leading zeros for numeric numbers)
        ls_db-document_no = |{ ls_db-document_no ALPHA = IN }|.
        ls_db-supplier    = |{ ls_create-Supplier ALPHA = IN }|.

        TRY.
            cl_numberrange_runtime=>number_get(
              EXPORTING
                nr_range_nr = '01'
                object      = 'ZNR_INTRAN'
                quantity    = 1
              IMPORTING
                number      = DATA(lv_number)
                returncode  = DATA(lv_rc) ).

            ls_db-transport_doc_no = lv_number.

          CATCH cx_number_ranges INTO DATA(lx_nr).
            " save phase cannot reject anymore – stop with a clear message
            RAISE SHORTDUMP TYPE cx_abap_invalid_value
              EXPORTING value = |ZNR_INTRAN: { lx_nr->get_text( ) }|.
        ENDTRY.

        ls_db-created_on = lv_today.

        INSERT zdt_int_sav_cbo FROM @ls_db.

      ENDLOOP.

    ENDIF.

    "---------------- UPDATE ----------------
    LOOP AT update-zrintsavcbo INTO DATA(ls_update).
      ls_db = CORRESPONDING #( ls_update MAPPING FROM ENTITY ).
      ls_db-document_no = |{ ls_db-document_no ALPHA = IN }|.
       ls_db-supplier    = |{ ls_update-Supplier ALPHA = IN }|.
      UPDATE zdt_int_sav_cbo FROM @ls_db.
    ENDLOOP.

    "---------------- DELETE ----------------
    LOOP AT delete-zrintsavcbo INTO DATA(ls_delete).
      DELETE FROM zdt_int_sav_cbo WHERE uuid = @ls_delete-UUID.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
