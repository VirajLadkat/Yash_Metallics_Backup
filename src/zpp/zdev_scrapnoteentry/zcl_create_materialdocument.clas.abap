*CLASS zcl_create_materialdocument DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension .
*
*    TYPES: BEGIN OF ty_heat_no_child,
*             material            TYPE string,
*             plant               TYPE string,
*             storagelocation     TYPE string,
*             goodsmovementtype   TYPE string,
*             goodsmovementrefdoctype TYPE string,
*             quantityinentryunit TYPE string,
*             entryunit           TYPE string,
*             manufacturingorder  TYPE string,
*             batch               TYPE string,
*           END OF ty_heat_no_child.
*
*    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
*      WITH NON-UNIQUE KEY material plant storagelocation .
*
*    TYPES: BEGIN OF ty_heat_no_details,
*             goodsmovementcode       TYPE string,
*             postingdate             TYPE string,
*             documentdate            TYPE string,
*             to_materialdocumentitem TYPE tt_heat_no_child,
*           END OF ty_heat_no_details.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS ZCL_CREATE_MATERIALDOCUMENT IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*
*    DATA: lv_error_msg TYPE string,
*          lv_msg_text  TYPE string,
*          wa_req       TYPE ty_heat_no_details.
*
*    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
*    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*
*    DATA(lv_body) = request->get_text( ).
*
*    TRY.
*
*        TRY.
*            xco_cp_json=>data->from_string( lv_body )->write_to( REF #( wa_req ) ).
**          CATCH cx_root INTO DATA(lx_json).
**            lv_msg_text = lx_json->get_longtext( ).
**            response->set_status( i_code = 400 ).
*            CATCH cx_root INTO DATA(lx_json).
*                lv_msg_text = lx_json->get_longtext( ).
*                IF lv_msg_text IS INITIAL.
*                  lv_msg_text = 'Invalid JSON payload received by ZHS_MATERIALDOCUMENTCREATE.'.
*                ENDIF.
*                response->set_status( i_code = 400 ).
*            response->set_text( lv_msg_text ).
*            RETURN.
*        ENDTRY.
*
*        IF wa_req-to_materialdocumentitem IS INITIAL.
*          response->set_status( i_code = 400 ).
*          response->set_text( 'No material document items supplied' ).
*          RETURN.
*        ENDIF.
*
*
*        DATA: lt_header TYPE TABLE FOR CREATE i_materialdocumenttp,
*              lt_item   TYPE TABLE FOR CREATE i_materialdocumenttp\_materialdocumentitem.
*
*        DATA: ls_header LIKE LINE OF lt_header,
*              ls_item   LIKE LINE OF lt_item,
*              ls_target LIKE LINE OF ls_item-%target.
*
*        CLEAR ls_header.
*        ls_header-%cid                       = 'My%CID_1'.
*        ls_header-goodsmovementcode          = wa_req-goodsmovementcode.
*        ls_header-postingdate                = wa_req-postingdate.
*        ls_header-documentdate               = wa_req-documentdate.
*        ls_header-%control-goodsmovementcode = cl_abap_behv=>flag_changed.
*        ls_header-%control-postingdate       = cl_abap_behv=>flag_changed.
*        ls_header-%control-documentdate      = cl_abap_behv=>flag_changed.
*        APPEND ls_header TO lt_header.
*
*        CLEAR ls_item.
*        ls_item-%cid_ref = 'My%CID_1'.
*
*
*     DATA(lv_material) = VALUE #( wa_req-to_materialdocumentitem[ 1 ]-material OPTIONAL ).
*
*    SELECT SINGLE baseunit
*    FROM i_product
*    WHERE product = @lv_material
*      INTO @DATA(lv_baseunit).
*
*
*        DATA(lv_index) = 0.
*        LOOP AT wa_req-to_materialdocumentitem INTO DATA(ls_any).
*          lv_index += 1.
*
*          CLEAR ls_target.
*          ls_target-%cid                          = |My%CID_{ lv_index }_001|.
*          ls_target-material                      = |{ ls_any-material ALPHA = IN }|.
*          ls_target-plant                         = ls_any-plant.
*          ls_target-storagelocation               = ls_any-storagelocation.
*          ls_target-goodsmovementtype             = ls_any-goodsmovementtype.
*          ls_target-GoodsMovementRefDocType       = ls_any-goodsmovementrefdoctype.
*          ls_target-quantityinentryunit           = CONV menge_d( ls_any-quantityinentryunit ).
*          ls_target-entryunit                     = lv_baseunit .
*          ls_target-manufacturingorder            = |{ ls_any-manufacturingorder ALPHA = IN }|.
*          ls_target-batch                        = ls_any-batch.
*
*          ls_target-%control-material             = cl_abap_behv=>flag_changed.
*          ls_target-%control-plant                = cl_abap_behv=>flag_changed.
*          ls_target-%control-storagelocation      = cl_abap_behv=>flag_changed.
*          ls_target-%control-goodsmovementtype    = cl_abap_behv=>flag_changed.
*          ls_target-%control-quantityinentryunit  = cl_abap_behv=>flag_changed.
*          ls_target-%control-entryunit            = cl_abap_behv=>flag_changed.
*          ls_target-%control-manufacturingorder   = cl_abap_behv=>flag_changed.
*          ls_target-%control-GoodsMovementRefDocType = cl_abap_behv=>flag_changed.
*          ls_target-%control-batch               = cl_abap_behv=>flag_changed.
*
*          APPEND ls_target TO ls_item-%target.
*        ENDLOOP.
*
*        APPEND ls_item TO lt_item.
*
*        TRY.
*            MODIFY ENTITIES OF i_materialdocumenttp
*              ENTITY materialdocument
*                CREATE FROM lt_header
*              ENTITY materialdocument
*                CREATE BY \_materialdocumentitem
*                FROM lt_item
*              MAPPED   DATA(ls_create_mapped)
*              FAILED   DATA(ls_create_failed)
*              REPORTED DATA(ls_create_reported).
**          CATCH cx_root INTO DATA(lx_root).
**            lv_msg_text = lx_root->get_longtext( ).
**            response->set_status( i_code = 500 ).
**            response->set_text( lv_msg_text ).
**            RETURN.
**        ENDTRY.
*            CATCH cx_root INTO DATA(lx_root).
*                lv_msg_text = lx_root->get_longtext( ).
*                IF lv_msg_text IS INITIAL.
*                  lv_msg_text = 'Exception raised during MODIFY ENTITIES of I_MATERIALDOCUMENTTP.'.
*                ENDIF.
*                response->set_status( i_code = 500 ).
*                response->set_text( lv_msg_text ).
*                RETURN.
*            ENDTRY.
*
*        IF ls_create_failed IS INITIAL.
*
*          COMMIT ENTITIES
*            RESPONSE OF i_materialdocumenttp
*            FAILED   DATA(commit_failed)
*            REPORTED DATA(commit_reported).
*
*          IF commit_failed IS INITIAL.
*
*            DATA(lv_matdoc) = ''.
*            READ TABLE ls_create_mapped-materialdocument INTO DATA(ls_mapped_hdr) INDEX 1.
*            IF sy-subrc = 0.
*              lv_matdoc = ls_mapped_hdr-materialdocument.
*            ENDIF.
*
*            LOOP AT commit_reported-materialdocument INTO DATA(ls_suc_header_msg).
*              IF ls_suc_header_msg-%msg IS NOT INITIAL.
*                TRY.
*                    lv_msg_text = ls_suc_header_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root INTO lx_root.
*                    lv_msg_text = lx_root->get_longtext( ).
*                ENDTRY.
*              ENDIF.
*            ENDLOOP.
*
*            IF lv_msg_text IS INITIAL.
*              lv_msg_text = |Material document { lv_matdoc } posted successfully|.
*            ELSE.
*              lv_msg_text = |{ lv_msg_text } (Doc: { lv_matdoc })|.
*            ENDIF.
*
*            response->set_status( i_code = 201 ).
*            response->set_text( lv_msg_text ).
*
*          ELSE.
*
*            LOOP AT commit_reported-materialdocument INTO DATA(ls_header_msg).
*              IF ls_header_msg-%msg IS NOT INITIAL.
*                TRY.
*                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root INTO lx_root.
*                    lv_msg_text = lx_root->get_longtext( ).
*                ENDTRY.
*                lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*              ENDIF.
*            ENDLOOP.
*
*            LOOP AT commit_reported-materialdocumentitem INTO DATA(ls_item_msg).
*              IF ls_item_msg-%msg IS NOT INITIAL.
*                TRY.
*                    lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root INTO lx_root.
*                    lv_msg_text = lx_root->get_longtext( ).
*                ENDTRY.
*                lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*              ENDIF.
*            ENDLOOP.
*
*            response->set_status( i_code = 500 ).
*            response->set_text( lv_error_msg ).
*
*          ENDIF.
*
**        ELSE.
**
**          LOOP AT ls_create_reported-materialdocument INTO DATA(ls_mod_header_msg).
**            IF ls_mod_header_msg-%msg IS NOT INITIAL.
**              TRY.
**                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
**                CATCH cx_root INTO lx_root.
**                  lv_msg_text = lx_root->get_longtext( ).
**              ENDTRY.
**              lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
**            ENDIF.
**          ENDLOOP.
**
**          LOOP AT ls_create_reported-materialdocumentitem INTO DATA(ls_mod_item_msg).
**            IF ls_mod_item_msg-%msg IS NOT INITIAL.
**              TRY.
**                  lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
**                CATCH cx_root INTO lx_root.
**                  lv_msg_text = lx_root->get_longtext( ).
**              ENDTRY.
**              lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
**            ENDIF.
**          ENDLOOP.
**
**          response->set_status( i_code = 400 ).
**          response->set_text( lv_error_msg ).
**
**        ENDIF.
*ELSE.
*
*          DATA(lv_had_msg_create) = abap_false.
*
*          LOOP AT ls_create_reported-materialdocument INTO DATA(ls_mod_header_msg).
*            IF ls_mod_header_msg-%msg IS NOT INITIAL.
*              lv_had_msg_create = abap_true.
*              TRY.
*                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
*                CATCH cx_root INTO lx_root.
*                  lv_msg_text = lx_root->get_longtext( ).
*              ENDTRY.
*              lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          LOOP AT ls_create_reported-materialdocumentitem INTO DATA(ls_mod_item_msg).
*            IF ls_mod_item_msg-%msg IS NOT INITIAL.
*              lv_had_msg_create = abap_true.
*              TRY.
*                  lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
*                CATCH cx_root INTO lx_root.
*                  lv_msg_text = lx_root->get_longtext( ).
*              ENDTRY.
*              lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          IF lv_had_msg_create = abap_false.
*            DATA(lv_fail_hdr) = lines( ls_create_failed-materialdocument ).
*            DATA(lv_fail_itm) = lines( ls_create_failed-materialdocumentitem ).
*
*            lv_error_msg =
*              |Material document creation failed but no detailed message was returned | &&
*              |by the RAP layer (Failed header entries: { lv_fail_hdr }, | &&
*              |Failed item entries: { lv_fail_itm }). Possible causes: authorization | &&
*              |(check yy1_autharisation), order/plant/storage location mismatch, | &&
*              |or ALPHA conversion issue on ORDERID/MATERIAL. Check ST22/SLG1 for details.|.
*
*            READ TABLE ls_create_failed-materialdocument INTO DATA(ls_fail_hdr) INDEX 1.
*            IF sy-subrc = 0.
*              lv_error_msg = |{ lv_error_msg } [fail-cause: { ls_fail_hdr-%fail-cause }]|.
*            ENDIF.
*          ENDIF.
*
*          response->set_status( i_code = 400 ).
*          response->set_text( lv_error_msg ).
*
*        ENDIF.
*
*      CATCH cx_root INTO DATA(lx_outer).
*
*      lv_msg_text = lx_outer->get_text( ).
*
*      IF lv_msg_text IS INITIAL.
*        lv_msg_text = lx_outer->get_longtext( ).
*      ENDIF.
*
*      IF lv_msg_text IS INITIAL.
*        lv_msg_text = 'Unknown error occurred while posting material document.'.
*      ENDIF.
*
*      response->set_status( i_code = 500 ).
*      response->set_text( lv_msg_text ).
*
*    ENDTRY.
*
*  ENDMETHOD.
*ENDCLASS.

CLASS zcl_create_materialdocument DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_heat_no_child,
             material                TYPE string,
             plant                   TYPE string,
             storagelocation         TYPE string,
             goodsmovementtype       TYPE string,
             goodsmovementrefdoctype TYPE string,
             quantityinentryunit     TYPE string,
             entryunit               TYPE string,
             manufacturingorder      TYPE string,
             batch                   TYPE string,
           END OF ty_heat_no_child.

    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
      WITH NON-UNIQUE KEY material plant storagelocation .

    TYPES: BEGIN OF ty_heat_no_details,
             goodsmovementcode       TYPE string,
             postingdate             TYPE string,
             documentdate            TYPE string,
             to_materialdocumentitem TYPE tt_heat_no_child,
           END OF ty_heat_no_details.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CREATE_MATERIALDOCUMENT IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string,
          wa_req       TYPE ty_heat_no_details.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(lv_body) = request->get_text( ).

    TRY.

        TRY.
            xco_cp_json=>data->from_string( lv_body )->write_to( REF #( wa_req ) ).
          CATCH cx_root INTO DATA(lx_json).
            lv_msg_text = lx_json->get_longtext( ).
            IF lv_msg_text IS INITIAL.
              lv_msg_text = 'Invalid JSON payload received by ZHS_MATERIALDOCUMENTCREATE.'.
            ENDIF.
            response->set_status( i_code = 400 ).
            response->set_text( lv_msg_text ).
            RETURN.
        ENDTRY.

        IF wa_req-to_materialdocumentitem IS INITIAL.
          response->set_status( i_code = 400 ).
          response->set_text( 'No material document items supplied' ).
          RETURN.
        ENDIF.

        DATA: lt_header TYPE TABLE FOR CREATE i_materialdocumenttp,
              lt_item   TYPE TABLE FOR CREATE i_materialdocumenttp\_materialdocumentitem.

        DATA: ls_header LIKE LINE OF lt_header,
              ls_item   LIKE LINE OF lt_item,
              ls_target LIKE LINE OF ls_item-%target.

        CLEAR ls_header.
        ls_header-%cid                       = 'My%CID_1'.
        ls_header-goodsmovementcode          = wa_req-goodsmovementcode.
        ls_header-postingdate                = wa_req-postingdate.
        ls_header-documentdate               = wa_req-documentdate.
        ls_header-%control-goodsmovementcode = cl_abap_behv=>flag_changed.
        ls_header-%control-postingdate       = cl_abap_behv=>flag_changed.
        ls_header-%control-documentdate      = cl_abap_behv=>flag_changed.
        APPEND ls_header TO lt_header.

        CLEAR ls_item.
        ls_item-%cid_ref = 'My%CID_1'.

        "<< FIX: unit is now determined per item, not from the first item only
        DATA lv_entryunit TYPE i_product-baseunit.

        DATA(lv_index) = 0.
        LOOP AT wa_req-to_materialdocumentitem INTO DATA(ls_any).
          lv_index += 1.

          "<< FIX: use the unit sent by the caller; fall back to THIS item's base unit
          CLEAR lv_entryunit.
          lv_entryunit = ls_any-entryunit.
          IF lv_entryunit IS INITIAL.
            DATA(lv_item_material) = |{ ls_any-material ALPHA = IN }|.
            SELECT SINGLE baseunit
              FROM i_product
              WHERE product = @lv_item_material
              INTO @lv_entryunit.
          ENDIF.

          CLEAR ls_target.
          ls_target-%cid                          = |My%CID_{ lv_index }_001|.
          ls_target-material                      = |{ ls_any-material ALPHA = IN }|.
          ls_target-plant                         = ls_any-plant.
          ls_target-storagelocation               = ls_any-storagelocation.
          ls_target-goodsmovementtype             = ls_any-goodsmovementtype.
          ls_target-goodsmovementrefdoctype       = ls_any-goodsmovementrefdoctype.
          ls_target-quantityinentryunit           = CONV menge_d( ls_any-quantityinentryunit ).
          ls_target-entryunit                     = lv_entryunit.            "<< FIX
          ls_target-manufacturingorder            = |{ ls_any-manufacturingorder ALPHA = IN }|.
          ls_target-batch                         = ls_any-batch.

          ls_target-%control-material                = cl_abap_behv=>flag_changed.
          ls_target-%control-plant                   = cl_abap_behv=>flag_changed.
          ls_target-%control-storagelocation         = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementtype       = cl_abap_behv=>flag_changed.
          ls_target-%control-quantityinentryunit     = cl_abap_behv=>flag_changed.
          ls_target-%control-entryunit               = cl_abap_behv=>flag_changed.
          ls_target-%control-manufacturingorder      = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementrefdoctype = cl_abap_behv=>flag_changed.
          ls_target-%control-batch                   = cl_abap_behv=>flag_changed.

          APPEND ls_target TO ls_item-%target.
        ENDLOOP.

        APPEND ls_item TO lt_item.

        TRY.
            MODIFY ENTITIES OF i_materialdocumenttp
              ENTITY materialdocument
                CREATE FROM lt_header
              ENTITY materialdocument
                CREATE BY \_materialdocumentitem
                FROM lt_item
              MAPPED   DATA(ls_create_mapped)
              FAILED   DATA(ls_create_failed)
              REPORTED DATA(ls_create_reported).
          CATCH cx_root INTO DATA(lx_root).
            lv_msg_text = lx_root->get_longtext( ).
            IF lv_msg_text IS INITIAL.
              lv_msg_text = 'Exception raised during MODIFY ENTITIES of I_MATERIALDOCUMENTTP.'.
            ENDIF.
            response->set_status( i_code = 500 ).
            response->set_text( lv_msg_text ).
            RETURN.
        ENDTRY.

        IF ls_create_failed IS INITIAL.

          COMMIT ENTITIES
            RESPONSE OF i_materialdocumenttp
            FAILED   DATA(commit_failed)
            REPORTED DATA(commit_reported).

          IF commit_failed IS INITIAL.

            DATA(lv_matdoc) = ''.
            READ TABLE ls_create_mapped-materialdocument INTO DATA(ls_mapped_hdr) INDEX 1.
            IF sy-subrc = 0.
              lv_matdoc = ls_mapped_hdr-materialdocument.
            ENDIF.

            LOOP AT commit_reported-materialdocument INTO DATA(ls_suc_header_msg).
              IF ls_suc_header_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_suc_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
              ENDIF.
            ENDLOOP.

            IF lv_msg_text IS INITIAL.
              lv_msg_text = |Material document { lv_matdoc } posted successfully|.
            ELSE.
              lv_msg_text = |{ lv_msg_text } (Doc: { lv_matdoc })|.
            ENDIF.

            response->set_status( i_code = 201 ).
            response->set_text( lv_msg_text ).

          ELSE.

            LOOP AT commit_reported-materialdocument INTO DATA(ls_header_msg).
              IF ls_header_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            LOOP AT commit_reported-materialdocumentitem INTO DATA(ls_item_msg).
              IF ls_item_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            response->set_status( i_code = 500 ).
            response->set_text( lv_error_msg ).

          ENDIF.

        ELSE.

          DATA(lv_had_msg_create) = abap_false.

          LOOP AT ls_create_reported-materialdocument INTO DATA(ls_mod_header_msg).
            IF ls_mod_header_msg-%msg IS NOT INITIAL.
              lv_had_msg_create = abap_true.
              TRY.
                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-materialdocumentitem INTO DATA(ls_mod_item_msg).
            IF ls_mod_item_msg-%msg IS NOT INITIAL.
              lv_had_msg_create = abap_true.
              TRY.
                  lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          IF lv_had_msg_create = abap_false.
            DATA(lv_fail_hdr) = lines( ls_create_failed-materialdocument ).
            DATA(lv_fail_itm) = lines( ls_create_failed-materialdocumentitem ).

            lv_error_msg =
              |Material document creation failed but no detailed message was returned | &&
              |by the RAP layer (Failed header entries: { lv_fail_hdr }, | &&
              |Failed item entries: { lv_fail_itm }). Possible causes: authorization | &&
              |(check yy1_autharisation), order/plant/storage location mismatch, | &&
              |or ALPHA conversion issue on ORDERID/MATERIAL. Check ST22/SLG1 for details.|.

            READ TABLE ls_create_failed-materialdocument INTO DATA(ls_fail_hdr) INDEX 1.
            IF sy-subrc = 0.
              lv_error_msg = |{ lv_error_msg } [fail-cause: { ls_fail_hdr-%fail-cause }]|.
            ENDIF.
          ENDIF.

          response->set_status( i_code = 400 ).
          response->set_text( lv_error_msg ).

        ENDIF.

      CATCH cx_root INTO DATA(lx_outer).

        lv_msg_text = lx_outer->get_text( ).
        IF lv_msg_text IS INITIAL.
          lv_msg_text = lx_outer->get_longtext( ).
        ENDIF.
        IF lv_msg_text IS INITIAL.
          lv_msg_text = 'Unknown error occurred while posting material document.'.
        ENDIF.

        response->set_status( i_code = 500 ).
        response->set_text( lv_msg_text ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
