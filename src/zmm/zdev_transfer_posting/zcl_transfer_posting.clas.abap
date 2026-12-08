CLASS zcl_transfer_posting DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_matdoc_item,
             plant               TYPE string,
             material            TYPE string,
             storagelocation     TYPE string,
             goodsmovementtype   TYPE string,
             entryunit           TYPE string,
             quantityinentryunit TYPE string,
             supplier            TYPE string,
           END OF ty_matdoc_item.

    TYPES tt_matdoc_item TYPE STANDARD TABLE OF ty_matdoc_item
    WITH NON-UNIQUE KEY plant material storagelocation.

    TYPES: BEGIN OF ty_matdoc_header,
             documentdate            TYPE string,
             postingdate             TYPE string,
             goodsmovementcode       TYPE string,
             to_materialdocumentitem TYPE tt_matdoc_item,
           END OF ty_matdoc_header.

    INTERFACES if_http_service_extension .
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_TRANSFER_POSTING IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA: lv_msg_text  TYPE string,
          lv_error_msg TYPE string,
          ls_payload   TYPE ty_matdoc_header,
*          ls_header LIKE LINE OF lt_header,
*          ls_target LIKE LINE OF ls_item-%target,
          lt_header    TYPE TABLE FOR CREATE i_materialdocumenttp,
          lt_item      TYPE TABLE FOR CREATE i_materialdocumenttp\_materialdocumentitem,
          lt_status    TYPE TABLE OF zdt_trnspstg_sts.

    DATA: ls_item   LIKE LINE OF lt_item.

    DATA(lv_payload) = request->get_text( ).

    TRY.
        TRY.
            xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
          CATCH cx_root INTO DATA(lx_root).
            lv_msg_text = lx_root->get_longtext( ).
            response->set_status( i_code = 400 ).
            response->set_text( lv_msg_text ).
        ENDTRY.

        APPEND VALUE #(
            %cid                       = 'My%CID_1'
            goodsmovementcode          = ls_payload-goodsmovementcode
            documentdate               = ls_payload-documentdate
            postingdate                = ls_payload-postingdate
            %control-goodsmovementcode = cl_abap_behv=>flag_changed
            %control-postingdate       = cl_abap_behv=>flag_changed
            %control-documentdate      = cl_abap_behv=>flag_changed
         ) TO lt_header.

        ls_item-%cid_ref = 'My%CID_1'.

        DATA(lv_index) = 0.

        LOOP AT ls_payload-to_materialdocumentitem INTO DATA(ls_matdoc_item).
          lv_index += 1.

          APPEND VALUE #(
              %cid                = |My%CID{ lv_index }|
              plant               = ls_matdoc_item-plant
              goodsmovementtype   = ls_matdoc_item-goodsmovementtype
              material            = |{ ls_matdoc_item-material ALPHA = IN }|
              storagelocation     = ls_matdoc_item-storagelocation
              quantityinentryunit = ls_matdoc_item-quantityinentryunit
              entryunit           = ls_matdoc_item-entryunit
              supplier            = |{ ls_matdoc_item-supplier ALPHA = IN }|
          ) TO ls_item-%target.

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
          CATCH cx_root INTO lx_root.
            lv_msg_text = lx_root->get_longtext( ).
            response->set_status( i_code = 500 ).
            response->set_text( lv_msg_text ).
        ENDTRY.

        IF ls_create_failed IS NOT INITIAL.

          LOOP AT ls_create_reported-materialdocument INTO DATA(ls_header_msg).
            IF ls_header_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-materialdocumentitem INTO DATA(ls_item_msg).
            IF ls_item_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Item { ls_item_msg-%cid } Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          IF lv_error_msg IS INITIAL.
            lv_error_msg = 'Material document creation failed with no detailed message.'.
          ENDIF.

          response->set_status( i_code = 500 ).
          response->set_text( lv_error_msg ).
          RETURN.
        ENDIF.

        COMMIT ENTITIES
            RESPONSE OF i_materialdocumenttp
            FAILED   DATA(ls_commit_failed)
            REPORTED DATA(ls_commit_reported).

        IF ls_commit_failed IS NOT INITIAL.

          LOOP AT ls_commit_reported-materialdocument INTO DATA(ls_commit_header_msg).
            IF ls_commit_header_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_commit_header_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_commit_reported-materialdocumentitem INTO DATA(ls_commit_item_msg).
            IF ls_commit_item_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_commit_item_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          IF lv_error_msg IS INITIAL.
            lv_error_msg = 'Material document commit failed with no detailed message.'.
          ENDIF.

          response->set_status( i_code = 500 ).
          response->set_text( lv_error_msg ).
          RETURN.
        ENDIF.


        LOOP AT ls_commit_reported-materialdocument INTO DATA(ls_commit_success_msg).
          IF ls_commit_success_msg-%msg IS NOT INITIAL.
            TRY.
                lv_msg_text = ls_commit_success_msg-%msg->if_message~get_text( ).
              CATCH cx_root INTO lx_root.
                lv_msg_text = lx_root->get_longtext( ).
            ENDTRY.
          ENDIF.
        ENDLOOP.


        DATA(lv_matdoc)      = VALUE #( ls_commit_reported-materialdocument[ 1 ]-materialdocument OPTIONAL ).
        DATA(lv_matdoc_year) = VALUE #( ls_commit_reported-materialdocument[ 1 ]-materialdocumentyear OPTIONAL ).

        TRY.
            MODIFY ENTITIES OF i_billingdocumenttp
              ENTITY billingdocument
              EXECUTE createfromsddocument AUTO FILL CID
              WITH VALUE #( ( %param = VALUE #(
              _control = VALUE #(
              defaultbillingdocumentdate = ls_payload-documentdate
              defaultbillingdocumenttype = 'JSN'
              %control = VALUE #(
              defaultbillingdocumentdate = if_abap_behv=>mk-on
              defaultbillingdocumenttype = if_abap_behv=>mk-on ) )
              _reference = VALUE #( ( sddocument = |{ lv_matdoc ALPHA = IN }|
                                      sddocumentcategory = 'W'
              %control = VALUE #(
              sddocument = if_abap_behv=>mk-on
              sddocumentcategory = if_abap_behv=>mk-on ) ) )
              %control = VALUE #(
              _control = if_abap_behv=>mk-on
              _reference = if_abap_behv=>mk-on ) ) ) )

              RESULT DATA(lt_result_bill)
              FAILED DATA(ls_failed_bill)
              REPORTED DATA(ls_reported_bill).
          CATCH cx_root INTO lx_root.
            lv_msg_text = lx_root->get_longtext( ).
            response->set_status( i_code = 500 ).
            response->set_text( lv_msg_text ).
        ENDTRY.
        IF ls_failed_bill IS INITIAL.

          COMMIT ENTITIES BEGIN
           RESPONSE OF i_billingdocumenttp
           FAILED DATA(ls_failed_commit)
           REPORTED DATA(ls_reported_commit).

          CONVERT KEY OF i_billingdocumenttp FROM lt_result_bill[ 1 ]-%param-%pid TO DATA(ls_billingdocument).

          COMMIT ENTITIES END.

          response->set_status( i_code = 201 ).
          response->set_text( lv_msg_text ).
        ELSE.
          LOOP AT ls_reported_bill-billingdocument INTO DATA(ls_bill_msg).
            DATA(lv_bill_text) = COND #(
              WHEN ls_bill_msg-%msg IS NOT INITIAL
              THEN ls_bill_msg-%msg->if_message~get_text( )
              ELSE '' ).
          ENDLOOP.
          response->set_status( i_code = 500 ).
          response->set_text( |{ lv_msg_text } { lv_error_msg } { lv_bill_text }| ).
        ENDIF.


      CATCH cx_root INTO lx_root.
        lv_msg_text = lx_root->get_longtext( ).
        response->set_status( i_code = 500 ).
        response->set_text( lv_error_msg ).
    ENDTRY.

  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    TRY.
        MODIFY ENTITIES OF i_billingdocumenttp
          ENTITY billingdocument
          EXECUTE createfromsddocument AUTO FILL CID
          WITH VALUE #( ( %param = VALUE #(
                            _control = VALUE #(
                              defaultbillingdocumentdate = '20260723'
                              defaultbillingdocumenttype = 'JSN'
                              %control = VALUE #(
                                defaultbillingdocumentdate = if_abap_behv=>mk-on
                                defaultbillingdocumenttype = if_abap_behv=>mk-on ) )
                            _reference = VALUE #( (
                              sddocument         = '4900001381'
                              sddocumentcategory = 'W' " 'W' targets material document sources
                              %control = VALUE #(
                                sddocument         = if_abap_behv=>mk-on
                                sddocumentcategory = if_abap_behv=>mk-on ) ) )
                            %control = VALUE #(
                              _control   = if_abap_behv=>mk-on
                              _reference = if_abap_behv=>mk-on ) ) ) )
          RESULT   DATA(lt_result_bill)
          FAILED   DATA(ls_failed_bill)
          REPORTED DATA(ls_reported_bill).
      CATCH cx_root INTO DATA(lx_root).
*        response->set_status( i_code = 500 ).
        DATA(lv_err) =  lx_root->get_longtext( ).
        RETURN.
    ENDTRY.

    " =====================================================================
    " STEP 4: EVALUATE RESULT & SAVE CHALLAN
    " =====================================================================
    IF ls_failed_bill IS INITIAL.

      COMMIT ENTITIES BEGIN
        RESPONSE OF i_billingdocumenttp
        FAILED   DATA(ls_failed_commit)
        REPORTED DATA(ls_reported_commit).

      IF lt_result_bill IS NOT INITIAL.
        " Safely convert the transactional PID to persistent Billing/Challan Number
        CONVERT KEY OF i_billingdocumenttp
          FROM lt_result_bill[ 1 ]-%param-%pid
          TO DATA(lv_final_billingdocument).
      ENDIF.

      COMMIT ENTITIES END.

      " Return valid transaction output to custom app
*            DATA(lv_success_json) = |\{ "status": "Success", "MaterialDocument": "{ lv_matdoc }", "SubconChallan": "{ lv_final_billingdocument }" \}|.
*            response->set_status( i_code = 201 ).
*            response->set_text( lv_success_json ).

    ELSE.
      " Extract error constraints passed back by standard SD Billing log validation
      DATA: lv_error_msg TYPE string.
      LOOP AT ls_reported_bill-billingdocument INTO DATA(ls_bill_msg).
        IF ls_bill_msg-%msg IS NOT INITIAL.
          lv_error_msg = |{ lv_error_msg }{ ls_bill_msg-%msg->if_message~get_text( ) }; |.
        ENDIF.
      ENDLOOP.

*      response->set_status( i_code = 400 ).
*      response->set_text( |Material Document { lv_matdoc } created, but JSN Challan execution failed: { lv_error_msg }| ).
    ENDIF.


  ENDMETHOD.
ENDCLASS.
