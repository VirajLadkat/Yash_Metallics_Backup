*═══════════════════════════════════════════════════════════════════
* FORM TEMP ROOT HANDLER
*═══════════════════════════════════════════════════════════════════
CLASS lhc_zi_form_temp DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zi_form_temp RESULT result.
ENDCLASS.

CLASS lhc_zi_form_temp IMPLEMENTATION.
  METHOD get_global_authorizations.
    result-%create = if_abap_behv=>auth-allowed.
    result-%update = if_abap_behv=>auth-allowed.
    result-%delete = if_abap_behv=>auth-allowed.
  ENDMETHOD.
ENDCLASS.


*═══════════════════════════════════════════════════════════════════
* XDP HANDLER
*═══════════════════════════════════════════════════════════════════
CLASS lhc_zi_xdp_store DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zi_xdp_store RESULT result.

    METHODS determineXdpVersion FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_xdp_store~determineXdpVersion.

    METHODS deactivateOtherXdpVersions FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_xdp_store~deactivateOtherXdpVersions.

    METHODS populateXdpFilename FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_xdp_store~populateXdpFilename.

    METHODS enforceXdpMaxVersions FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_xdp_store~enforceXdpMaxVersions.

    METHODS validateXdpSingleActive FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_xdp_store~validateXdpSingleActive.

ENDCLASS.

CLASS lhc_zi_xdp_store IMPLEMENTATION.

  METHOD get_instance_features.
    result = VALUE #( FOR key IN keys
                      ( %tky            = key-%tky
                        %field-Isactive = if_abap_behv=>fc-f-unrestricted ) ).
  ENDMETHOD.


  METHOD determineXdpVersion.
*--------------------------------------------------------------------
* On create:
*   1. Assign next version number
*   2. Auto-set new version as active
*   3. Deactivate all other versions (siblings)
*   4. *** Prune oldest inactive version if total would exceed 3 ***
*      Pruning is done HERE (not in a separate determination) because
*      the new draft row only exists in the RAP buffer at this point —
*      a separate determination cannot reliably see it via SELECT on
*      the draft table, causing the > 3 check to never trigger.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xdp_store
        FIELDS ( Templatename Version Versionuuid Isactive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xdp_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_update_version  TYPE TABLE FOR UPDATE zi_form_temp\\zi_xdp_store.
    DATA lt_update_isactive TYPE TABLE FOR UPDATE zi_form_temp\\zi_xdp_store.

    LOOP AT lt_xdp_instances INTO DATA(ls_xdp).

      IF ls_xdp-Version IS INITIAL OR ls_xdp-Version = 0.

        " ── Step 1: determine next version number ──────────────────
        SELECT SINGLE MAX( version )
          FROM zdt_xdp_store
          WHERE templatename = @ls_xdp-Templatename
          INTO @DATA(lv_max_active).

        SELECT SINGLE MAX( version )
          FROM zdt_xdp_store_d
          WHERE templatename = @ls_xdp-Templatename
          INTO @DATA(lv_max_draft).

        DATA(lv_new_version) = COND int2(
          WHEN lv_max_draft > lv_max_active
          THEN lv_max_draft + 1
          ELSE lv_max_active + 1 ).

        " ── Step 2: version number update ──────────────────────────
        APPEND VALUE #(
          %tky    = ls_xdp-%tky
          Version = lv_new_version
        ) TO lt_update_version.

        " ── Step 3: mark new record as active ──────────────────────
        APPEND VALUE #(
          %tky     = ls_xdp-%tky
          Isactive = abap_true
        ) TO lt_update_isactive.

        " ── Step 4: get sibling keys from draft table ───────────────
        " Exclude the current new record's versionuuid
        SELECT versionuuid, version, isactive
          FROM zdt_xdp_store_d
          WHERE templatename             = @ls_xdp-Templatename
            AND versionuuid              <> @ls_xdp-Versionuuid
            AND draftentityoperationcode <> 'D'
          ORDER BY version ASCENDING
          INTO TABLE @DATA(lt_sibling_rows).

        IF lt_sibling_rows IS NOT INITIAL.

          " ── Step 4a: deactivate all siblings ─────────────────────
          DATA lt_read_keys TYPE TABLE FOR READ IMPORT zi_form_temp\\zi_xdp_store.

          LOOP AT lt_sibling_rows INTO DATA(ls_sib_row).
            APPEND VALUE #(
              %is_draft    = if_abap_behv=>mk-on
              Versionuuid  = ls_sib_row-versionuuid
              Templatename = ls_xdp-Templatename
            ) TO lt_read_keys.
          ENDLOOP.

          READ ENTITIES OF zi_form_temp IN LOCAL MODE
            ENTITY zi_xdp_store
              FIELDS ( Templatename Version Isactive )
              WITH lt_read_keys
            RESULT DATA(lt_siblings)
            FAILED DATA(lt_failed_sibs).

          DATA lt_deactivate TYPE TABLE FOR UPDATE zi_form_temp\\zi_xdp_store.
          CLEAR lt_deactivate.

          LOOP AT lt_siblings INTO DATA(ls_sib).
            APPEND VALUE #(
              %tky     = ls_sib-%tky
              Isactive = abap_false
            ) TO lt_deactivate.
          ENDLOOP.

          IF lt_deactivate IS NOT INITIAL.
            MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
              ENTITY zi_xdp_store
                UPDATE FIELDS ( Isactive )
                WITH lt_deactivate
              REPORTED DATA(lt_rep_deact_ignored).
          ENDIF.

          " ── Step 4b: prune oldest inactive if siblings >= 3 ──────
          " siblings table already excludes the new record, so
          " siblings >= 3 means total (including new) would be >= 4.
          IF lines( lt_sibling_rows ) >= 3.

            " Find the oldest inactive sibling (lowest version, inactive)
            LOOP AT lt_sibling_rows INTO DATA(ls_candidate)
              WHERE isactive = abap_false.
              " lt_sibling_rows is sorted ascending by version,
              " so first inactive hit = oldest inactive.

              DATA lt_delete TYPE TABLE FOR DELETE zi_form_temp\\zi_xdp_store.

              APPEND VALUE #(
                %is_draft    = if_abap_behv=>mk-on
                Templatename = ls_xdp-Templatename
                Versionuuid  = ls_candidate-versionuuid
              ) TO lt_delete.

              MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
                ENTITY zi_xdp_store
                  DELETE
                  FROM lt_delete
                REPORTED DATA(lt_rep_del_ignored).

              EXIT. " only delete the single oldest inactive one

            ENDLOOP.

          ENDIF.

        ENDIF.

      ENDIF.

    ENDLOOP.

    IF lt_update_version IS NOT INITIAL.
      MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
        ENTITY zi_xdp_store
          UPDATE FIELDS ( Version )
          WITH lt_update_version
        REPORTED DATA(lt_rep_ver_ignored).
    ENDIF.

    IF lt_update_isactive IS NOT INITIAL.
      MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
        ENTITY zi_xdp_store
          UPDATE FIELDS ( Isactive )
          WITH lt_update_isactive
        REPORTED DATA(lt_rep_act_ignored).
    ENDIF.

  ENDMETHOD.


  METHOD deactivateOtherXdpVersions.
*--------------------------------------------------------------------
* Fires when user manually sets Isactive = true on existing version.
* Deactivates all other versions using draft table keys.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xdp_store
        FIELDS ( Templatename Version Versionuuid Isactive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xdp_instances)
      FAILED DATA(lt_failed_ignored).

    LOOP AT lt_xdp_instances INTO DATA(ls_xdp).

      IF ls_xdp-Isactive = abap_true.

        SELECT versionuuid
          FROM zdt_xdp_store_d
          WHERE templatename             = @ls_xdp-Templatename
            AND versionuuid              <> @ls_xdp-Versionuuid
            AND draftentityoperationcode <> 'D'
          INTO TABLE @DATA(lt_sibling_keys).

        IF lt_sibling_keys IS NOT INITIAL.

          DATA lt_read_keys TYPE TABLE FOR READ IMPORT zi_form_temp\\zi_xdp_store.

          LOOP AT lt_sibling_keys INTO DATA(ls_sib_key).
            APPEND VALUE #(
              %is_draft    = if_abap_behv=>mk-on
              Versionuuid  = ls_sib_key-versionuuid
              Templatename = ls_xdp-Templatename
            ) TO lt_read_keys.
          ENDLOOP.

          READ ENTITIES OF zi_form_temp IN LOCAL MODE
            ENTITY zi_xdp_store
              FIELDS ( Templatename Version Isactive )
              WITH lt_read_keys
            RESULT DATA(lt_siblings)
            FAILED DATA(lt_failed_sibs).

          DATA lt_deactivate TYPE TABLE FOR UPDATE zi_form_temp\\zi_xdp_store.
          CLEAR lt_deactivate.

          LOOP AT lt_siblings INTO DATA(ls_sib).
            APPEND VALUE #(
              %tky     = ls_sib-%tky
              Isactive = abap_false
            ) TO lt_deactivate.
          ENDLOOP.

          IF lt_deactivate IS NOT INITIAL.
            MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
              ENTITY zi_xdp_store
                UPDATE FIELDS ( Isactive )
                WITH lt_deactivate
              REPORTED DATA(lt_rep_ignored).
          ENDIF.

        ENDIF.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD populateXdpFilename.
*--------------------------------------------------------------------
* Fires when Formtemplate field is modified.
* Populates Filename and Mimetype if not already set.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xdp_store
        FIELDS ( Templatename Version Formtemplate Filename Mimetype )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xdp_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_update TYPE TABLE FOR UPDATE zi_form_temp\\zi_xdp_store.

    LOOP AT lt_xdp_instances INTO DATA(ls_xdp).

      IF ls_xdp-Formtemplate IS NOT INITIAL.

        IF ls_xdp-Filename IS INITIAL.
          DATA(lv_filename) = |{ ls_xdp-Templatename }_v{ ls_xdp-Version }.xdp|.
        ELSE.
          lv_filename = ls_xdp-Filename.
        ENDIF.

        DATA(lv_mimetype) = COND #(
          WHEN ls_xdp-Mimetype IS INITIAL
          THEN 'application/vnd.adobe.xdp+xml'
          ELSE ls_xdp-Mimetype ).

        APPEND VALUE #(
          %tky     = ls_xdp-%tky
          Filename = lv_filename
          Mimetype = lv_mimetype
        ) TO lt_update.

      ENDIF.

    ENDLOOP.

    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
        ENTITY zi_xdp_store
          UPDATE FIELDS ( Filename Mimetype )
          WITH lt_update
        REPORTED DATA(lt_reported_ignored).
    ENDIF.

  ENDMETHOD.


  METHOD enforceXdpMaxVersions.
*--------------------------------------------------------------------
* VALIDATE ON SAVE — read-only phase, MODIFY ENTITIES not allowed.
*
* determineXdpVersion already pruned any oldest inactive version.
* We only block here when the oldest is still active — meaning the
* user must manually deactivate it before a 4th version can be added.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xdp_store
        FIELDS ( Templatename Version )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xdp_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_templates TYPE TABLE OF zde_template WITH EMPTY KEY.

    LOOP AT lt_xdp_instances INTO DATA(ls_instance).
      IF NOT line_exists( lt_templates[ table_line = ls_instance-Templatename ] ).
        APPEND ls_instance-Templatename TO lt_templates.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_templates INTO DATA(lv_template).

      SELECT templatename, version, isactive
        FROM zdt_xdp_store_d
        WHERE templatename             = @lv_template
          AND draftentityoperationcode <> 'D'
        ORDER BY version ASCENDING
        INTO TABLE @DATA(lt_versions).

      IF lines( lt_versions ) > 3.

        DATA(ls_oldest) = lt_versions[ 1 ].

        IF ls_oldest-isactive = abap_true.

          DATA(ls_trigger) = lt_xdp_instances[
                               KEY primary_key
                               COMPONENTS Templatename = lv_template ].

          APPEND VALUE #( %tky = ls_trigger-%tky )
            TO failed-zi_xdp_store.

          APPEND VALUE #(
            %tky             = ls_trigger-%tky
            %msg             = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = |Cannot add version: template { lv_template } | &
                                            |already has 3 versions and the oldest | &
                                            |(version { ls_oldest-version }) is still active. | &
                                            |Deactivate it first so it can be removed.| )
            %element-Version = if_abap_behv=>mk-on
          ) TO reported-zi_xdp_store.

        ENDIF.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD validateXdpSingleActive.
*--------------------------------------------------------------------
* Validates that only one XDP version is active per template.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xdp_store
        FIELDS ( Templatename Version Isactive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xdp_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_templates TYPE TABLE OF zde_template WITH EMPTY KEY.

    LOOP AT lt_xdp_instances INTO DATA(ls_instance).
      IF NOT line_exists( lt_templates[ table_line = ls_instance-Templatename ] ).
        APPEND ls_instance-Templatename TO lt_templates.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_templates INTO DATA(lv_template).

      SELECT COUNT(*)
        FROM zdt_xdp_store_d
        WHERE templatename             = @lv_template
          AND isactive                 = @abap_true
          AND draftentityoperationcode <> 'D'
        INTO @DATA(lv_active_count).

      IF lv_active_count > 1.

        LOOP AT lt_xdp_instances INTO DATA(ls_xdp)
          WHERE Templatename = lv_template.

          APPEND VALUE #( %tky = ls_xdp-%tky )
            TO failed-zi_xdp_store.

          APPEND VALUE #(
            %tky              = ls_xdp-%tky
            %msg              = new_message_with_text(
                                  severity = if_abap_behv_message=>severity-error
                                  text     = |Template { lv_template }: only one XDP | &
                                             |version can be active at a time. | &
                                             |Please deactivate the others before saving.| )
            %element-Isactive = if_abap_behv=>mk-on
          ) TO reported-zi_xdp_store.

        ENDLOOP.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.


*═══════════════════════════════════════════════════════════════════
* XSD HANDLER
*═══════════════════════════════════════════════════════════════════
CLASS lhc_zi_xsd_store DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR zi_xsd_store RESULT result.

    METHODS determineXsdVersion FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_xsd_store~determineXsdVersion.

    METHODS deactivateOtherXsdVersions FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_xsd_store~deactivateOtherXsdVersions.

    METHODS populateXsdFilename FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zi_xsd_store~populateXsdFilename.

    METHODS enforceXsdMaxVersions FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_xsd_store~enforceXsdMaxVersions.

    METHODS validateXsdSingleActive FOR VALIDATE ON SAVE
      IMPORTING keys FOR zi_xsd_store~validateXsdSingleActive.

ENDCLASS.

CLASS lhc_zi_xsd_store IMPLEMENTATION.

  METHOD get_instance_features.
    result = VALUE #( FOR key IN keys
                      ( %tky            = key-%tky
                        %field-Isactive = if_abap_behv=>fc-f-unrestricted ) ).
  ENDMETHOD.


  METHOD determineXsdVersion.
*--------------------------------------------------------------------
* On create:
*   1. Assign next version number
*   2. Auto-set new version as active
*   3. Deactivate all other versions (siblings)
*   4. *** Prune oldest inactive version if total would exceed 3 ***
*      Same timing fix as determineXdpVersion — pruning done here
*      so the RAP buffer state is consistent.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xsd_store
        FIELDS ( Templatename Version Versionuuid Isactive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xsd_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_update_version  TYPE TABLE FOR UPDATE zi_form_temp\\zi_xsd_store.
    DATA lt_update_isactive TYPE TABLE FOR UPDATE zi_form_temp\\zi_xsd_store.

    LOOP AT lt_xsd_instances INTO DATA(ls_xsd).

      IF ls_xsd-Version IS INITIAL OR ls_xsd-Version = 0.

        SELECT SINGLE MAX( version )
          FROM zdt_xsd_store
          WHERE templatename = @ls_xsd-Templatename
          INTO @DATA(lv_max_active).

        SELECT SINGLE MAX( version )
          FROM zdt_xsd_store_d
          WHERE templatename = @ls_xsd-Templatename
          INTO @DATA(lv_max_draft).

        DATA(lv_new_version) = COND int2(
          WHEN lv_max_draft > lv_max_active
          THEN lv_max_draft + 1
          ELSE lv_max_active + 1 ).

        APPEND VALUE #(
          %tky    = ls_xsd-%tky
          Version = lv_new_version
        ) TO lt_update_version.

        APPEND VALUE #(
          %tky     = ls_xsd-%tky
          Isactive = abap_true
        ) TO lt_update_isactive.

        SELECT versionuuid, version, isactive
          FROM zdt_xsd_store_d
          WHERE templatename             = @ls_xsd-Templatename
            AND versionuuid              <> @ls_xsd-Versionuuid
            AND draftentityoperationcode <> 'D'
          ORDER BY version ASCENDING
          INTO TABLE @DATA(lt_sibling_rows).

        IF lt_sibling_rows IS NOT INITIAL.

          " ── Deactivate all siblings ──────────────────────────────
          DATA lt_read_keys TYPE TABLE FOR READ IMPORT zi_form_temp\\zi_xsd_store.

          LOOP AT lt_sibling_rows INTO DATA(ls_sib_row).
            APPEND VALUE #(
              %is_draft    = if_abap_behv=>mk-on
              Versionuuid  = ls_sib_row-versionuuid
              Templatename = ls_xsd-Templatename
            ) TO lt_read_keys.
          ENDLOOP.

          READ ENTITIES OF zi_form_temp IN LOCAL MODE
            ENTITY zi_xsd_store
              FIELDS ( Templatename Version Isactive )
              WITH lt_read_keys
            RESULT DATA(lt_siblings)
            FAILED DATA(lt_failed_sibs).

          DATA lt_deactivate TYPE TABLE FOR UPDATE zi_form_temp\\zi_xsd_store.
          CLEAR lt_deactivate.

          LOOP AT lt_siblings INTO DATA(ls_sib).
            APPEND VALUE #(
              %tky     = ls_sib-%tky
              Isactive = abap_false
            ) TO lt_deactivate.
          ENDLOOP.

          IF lt_deactivate IS NOT INITIAL.
            MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
              ENTITY zi_xsd_store
                UPDATE FIELDS ( Isactive )
                WITH lt_deactivate
              REPORTED DATA(lt_rep_deact_ignored).
          ENDIF.

          " ── Prune oldest inactive if siblings >= 3 ───────────────
          IF lines( lt_sibling_rows ) >= 3.

            LOOP AT lt_sibling_rows INTO DATA(ls_candidate)
              WHERE isactive = abap_false.

              DATA lt_delete TYPE TABLE FOR DELETE zi_form_temp\\zi_xsd_store.

              APPEND VALUE #(
                %is_draft    = if_abap_behv=>mk-on
                Templatename = ls_xsd-Templatename
                Versionuuid  = ls_candidate-versionuuid
              ) TO lt_delete.

              MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
                ENTITY zi_xsd_store
                  DELETE
                  FROM lt_delete
                REPORTED DATA(lt_rep_del_ignored).

              EXIT. " only delete the single oldest inactive one

            ENDLOOP.

          ENDIF.

        ENDIF.

      ENDIF.

    ENDLOOP.

    IF lt_update_version IS NOT INITIAL.
      MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
        ENTITY zi_xsd_store
          UPDATE FIELDS ( Version )
          WITH lt_update_version
        REPORTED DATA(lt_rep_ver_ignored).
    ENDIF.

    IF lt_update_isactive IS NOT INITIAL.
      MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
        ENTITY zi_xsd_store
          UPDATE FIELDS ( Isactive )
          WITH lt_update_isactive
        REPORTED DATA(lt_rep_act_ignored).
    ENDIF.

  ENDMETHOD.


  METHOD deactivateOtherXsdVersions.
*--------------------------------------------------------------------
* Fires when user manually sets Isactive = true on existing version.
* Deactivates all other versions using draft table keys.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xsd_store
        FIELDS ( Templatename Version Versionuuid Isactive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xsd_instances)
      FAILED DATA(lt_failed_ignored).

    LOOP AT lt_xsd_instances INTO DATA(ls_xsd).

      IF ls_xsd-Isactive = abap_true.

        SELECT versionuuid
          FROM zdt_xsd_store_d
          WHERE templatename             = @ls_xsd-Templatename
            AND versionuuid              <> @ls_xsd-Versionuuid
            AND draftentityoperationcode <> 'D'
          INTO TABLE @DATA(lt_sibling_keys).

        IF lt_sibling_keys IS NOT INITIAL.

          DATA lt_read_keys TYPE TABLE FOR READ IMPORT zi_form_temp\\zi_xsd_store.

          LOOP AT lt_sibling_keys INTO DATA(ls_sib_key).
            APPEND VALUE #(
              %is_draft    = if_abap_behv=>mk-on
              Versionuuid  = ls_sib_key-versionuuid
              Templatename = ls_xsd-Templatename
            ) TO lt_read_keys.
          ENDLOOP.

          READ ENTITIES OF zi_form_temp IN LOCAL MODE
            ENTITY zi_xsd_store
              FIELDS ( Templatename Version Isactive )
              WITH lt_read_keys
            RESULT DATA(lt_siblings)
            FAILED DATA(lt_failed_sibs).

          DATA lt_deactivate TYPE TABLE FOR UPDATE zi_form_temp\\zi_xsd_store.
          CLEAR lt_deactivate.

          LOOP AT lt_siblings INTO DATA(ls_sib).
            APPEND VALUE #(
              %tky     = ls_sib-%tky
              Isactive = abap_false
            ) TO lt_deactivate.
          ENDLOOP.

          IF lt_deactivate IS NOT INITIAL.
            MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
              ENTITY zi_xsd_store
                UPDATE FIELDS ( Isactive )
                WITH lt_deactivate
              REPORTED DATA(lt_rep_ignored).
          ENDIF.

        ENDIF.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD populateXsdFilename.
*--------------------------------------------------------------------
* Fires when Formtemplate field is modified.
* Populates Filename and Mimetype if not already set.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xsd_store
        FIELDS ( Templatename Version Formtemplate Filename Mimetype )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xsd_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_update TYPE TABLE FOR UPDATE zi_form_temp\\zi_xsd_store.

    LOOP AT lt_xsd_instances INTO DATA(ls_xsd).

      IF ls_xsd-Formtemplate IS NOT INITIAL.

        IF ls_xsd-Filename IS INITIAL.
          DATA(lv_filename) = |{ ls_xsd-Templatename }_v{ ls_xsd-Version }.xsd|.
        ELSE.
          lv_filename = ls_xsd-Filename.
        ENDIF.

        DATA(lv_mimetype) = COND #(
          WHEN ls_xsd-Mimetype IS INITIAL
          THEN 'application/xml'
          ELSE ls_xsd-Mimetype ).

        APPEND VALUE #(
          %tky     = ls_xsd-%tky
          Filename = lv_filename
          Mimetype = lv_mimetype
        ) TO lt_update.

      ENDIF.

    ENDLOOP.

    IF lt_update IS NOT INITIAL.
      MODIFY ENTITIES OF zi_form_temp IN LOCAL MODE
        ENTITY zi_xsd_store
          UPDATE FIELDS ( Filename Mimetype )
          WITH lt_update
        REPORTED DATA(lt_reported_ignored).
    ENDIF.

  ENDMETHOD.


  METHOD enforceXsdMaxVersions.
*--------------------------------------------------------------------
* VALIDATE ON SAVE — read-only phase, MODIFY ENTITIES not allowed.
*
* determineXsdVersion already pruned any oldest inactive version.
* We only block here when the oldest is still active — meaning the
* user must manually deactivate it before a 4th version can be added.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xsd_store
        FIELDS ( Templatename Version )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xsd_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_templates TYPE TABLE OF zde_template WITH EMPTY KEY.

    LOOP AT lt_xsd_instances INTO DATA(ls_instance).
      IF NOT line_exists( lt_templates[ table_line = ls_instance-Templatename ] ).
        APPEND ls_instance-Templatename TO lt_templates.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_templates INTO DATA(lv_template).

      SELECT templatename, version, isactive
        FROM zdt_xsd_store_d
        WHERE templatename             = @lv_template
          AND draftentityoperationcode <> 'D'
        ORDER BY version ASCENDING
        INTO TABLE @DATA(lt_versions).

      IF lines( lt_versions ) > 3.

        DATA(ls_oldest) = lt_versions[ 1 ].

        IF ls_oldest-isactive = abap_true.

          DATA(ls_trigger) = lt_xsd_instances[
                               KEY primary_key
                               COMPONENTS Templatename = lv_template ].

          APPEND VALUE #( %tky = ls_trigger-%tky )
            TO failed-zi_xsd_store.

          APPEND VALUE #(
            %tky             = ls_trigger-%tky
            %msg             = new_message_with_text(
                                 severity = if_abap_behv_message=>severity-error
                                 text     = |Cannot add version: template { lv_template } | &
                                            |already has 3 versions and the oldest | &
                                            |(version { ls_oldest-version }) is still active. | &
                                            |Deactivate it first so it can be removed.| )
            %element-Version = if_abap_behv=>mk-on
          ) TO reported-zi_xsd_store.

        ENDIF.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.


  METHOD validateXsdSingleActive.
*--------------------------------------------------------------------
* Validates that only one XSD version is active per template.
*--------------------------------------------------------------------
    READ ENTITIES OF zi_form_temp IN LOCAL MODE
      ENTITY zi_xsd_store
        FIELDS ( Templatename Version Isactive )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_xsd_instances)
      FAILED DATA(lt_failed_ignored).

    DATA lt_templates TYPE TABLE OF zde_template WITH EMPTY KEY.

    LOOP AT lt_xsd_instances INTO DATA(ls_instance).
      IF NOT line_exists( lt_templates[ table_line = ls_instance-Templatename ] ).
        APPEND ls_instance-Templatename TO lt_templates.
      ENDIF.
    ENDLOOP.

    LOOP AT lt_templates INTO DATA(lv_template).

      SELECT COUNT(*)
        FROM zdt_xsd_store_d
        WHERE templatename             = @lv_template
          AND isactive                 = @abap_true
          AND draftentityoperationcode <> 'D'
        INTO @DATA(lv_active_count).

      IF lv_active_count > 1.

        LOOP AT lt_xsd_instances INTO DATA(ls_xsd)
          WHERE Templatename = lv_template.

          APPEND VALUE #( %tky = ls_xsd-%tky )
            TO failed-zi_xsd_store.

          APPEND VALUE #(
            %tky              = ls_xsd-%tky
            %msg              = new_message_with_text(
                                  severity = if_abap_behv_message=>severity-error
                                  text     = |Template { lv_template }: only one XSD | &
                                             |version can be active at a time. | &
                                             |Please deactivate the others before saving.| )
            %element-Isactive = if_abap_behv=>mk-on
          ) TO reported-zi_xsd_store.

        ENDLOOP.

      ENDIF.

    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
