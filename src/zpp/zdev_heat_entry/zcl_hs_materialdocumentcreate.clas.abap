CLASS zcl_hs_materialdocumentcreate DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .
    TYPES: BEGIN OF ty_heat_no_child,

             material                     TYPE string,
             plant                        TYPE string,
             storagelocation              TYPE string,
             batch                        TYPE string,
             issuingorreceivingstorageloc TYPE string,
             goodsmovementtype            TYPE string,
             quantityinentryunit          TYPE string,
             entryunit                    TYPE string,
             manufacturingorder           TYPE string,
             salesorder                   TYPE string,
             salesorderitem               TYPE string,
             materialdocumentitemtext     TYPE string,
             goodsmovementrefdoctype      TYPE string,
             iscompletelydelivered        TYPE string,
             specialstockidfgsalesorder   TYPE string,

           END OF ty_heat_no_child.

    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
      WITH NON-UNIQUE KEY material plant storagelocation batch.


    TYPES: BEGIN OF ty_heat_no_details,

             goodsmovementcode       TYPE string,
             postingdate             TYPE string,
             documentdate            TYPE string,
             to_materialdocumentitem TYPE tt_heat_no_child,

           END OF ty_heat_no_details.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_MATERIALDOCUMENTCREATE IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg     TYPE string,
          lv_pir_number    TYPE string,
          lv_msg_text      TYPE string,
          lv_formatted_msg TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(body)  = request->get_text(  ).
    DATA: wa_req TYPE ty_heat_no_details .
    TRY.
        TRY.
            xco_cp_json=>data->from_string( body )->write_to( REF #(  wa_req ) ).
          CATCH cx_root INTO DATA(lx_root).
            " If message extraction fails, use generic message
            lv_msg_text = lx_root->get_longtext( ).
            response->set_status( i_code = 400 ).
            " Return accumulated error messages to client
            response->set_text( lv_error_msg ).
        ENDTRY.
        DATA: lt_header TYPE TABLE FOR CREATE i_materialdocumenttp,
              lt_item   TYPE TABLE FOR CREATE i_materialdocumenttp\_materialdocumentitem.

        DATA: ls_header LIKE LINE OF lt_header,
              ls_item   LIKE LINE OF lt_item,
              ls_target LIKE LINE OF ls_item-%target.

        " header
        CLEAR ls_header.
        ls_header-%cid                       = 'My%CID_1'.
        ls_header-goodsmovementcode          = wa_req-goodsmovementcode.
        ls_header-postingdate                = wa_req-postingdate.
        ls_header-documentdate               = wa_req-documentdate.
        ls_header-%control-goodsmovementcode = cl_abap_behv=>flag_changed.
        ls_header-%control-postingdate       = cl_abap_behv=>flag_changed.
        ls_header-%control-documentdate      = cl_abap_behv=>flag_changed.
        APPEND ls_header TO lt_header.

        " items - deep create
        CLEAR ls_item.
        ls_item-%cid_ref = 'My%CID_1'.

        DATA(lv_index) = 0.
        LOOP AT wa_req-to_materialdocumentitem INTO DATA(ls_any).
          lv_index += 1.

          CLEAR ls_target.
          ls_target-%cid                                = |My%CID_{ lv_index }_001|.
          ls_target-material                            = |{ ls_any-material ALPHA = IN }|.
          ls_target-plant                               = ls_any-plant.
          ls_target-storagelocation                     = ls_any-storagelocation.
          ls_target-batch                               = ls_any-batch.
          ls_target-issuingorreceivingstorageloc        = ls_any-issuingorreceivingstorageloc.
          ls_target-goodsmovementtype                   = ls_any-goodsmovementtype.
          ls_target-quantityinentryunit                 = CONV menge_d( ls_any-quantityinentryunit ).
          ls_target-entryunit                           = ls_any-entryunit.
          ls_target-manufacturingorder                  = |{ ls_any-manufacturingorder ALPHA = IN }|.
          ls_target-salesorder                          = ls_any-salesorder.
          ls_target-salesorderitem                      = ls_any-salesorderitem.
          ls_target-materialdocumentitemtext            = ls_any-materialdocumentitemtext.
          ls_target-goodsmovementrefdoctype             = ls_any-goodsmovementrefdoctype.
          ls_target-iscompletelydelivered               = ls_any-iscompletelydelivered.
          ls_target-specialstockidfgsalesorder          = ls_any-specialstockidfgsalesorder.

          ls_target-%control-material                     = cl_abap_behv=>flag_changed.
          ls_target-%control-plant                        = cl_abap_behv=>flag_changed.
          ls_target-%control-storagelocation              = cl_abap_behv=>flag_changed.
          ls_target-%control-batch                        = cl_abap_behv=>flag_changed.
          ls_target-%control-issuingorreceivingstorageloc = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementtype            = cl_abap_behv=>flag_changed.
          ls_target-%control-quantityinentryunit          = cl_abap_behv=>flag_changed.
          ls_target-%control-entryunit                    = cl_abap_behv=>flag_changed.
          ls_target-%control-manufacturingorder           = cl_abap_behv=>flag_changed.
          ls_target-%control-salesorder                   = cl_abap_behv=>flag_changed.
          ls_target-%control-materialdocumentitemtext     = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementrefdoctype      = cl_abap_behv=>flag_changed.
          ls_target-%control-iscompletelydelivered        = cl_abap_behv=>flag_changed.
          ls_target-%control-specialstockidfgsalesorder   = cl_abap_behv=>flag_changed.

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
          CATCH cx_root INTO lx_root.
            " If message extraction fails, use generic message
            lv_msg_text = lx_root->get_longtext( ).
        ENDTRY.

        IF ls_create_failed IS INITIAL.
          COMMIT ENTITIES
           RESPONSE OF i_materialdocumenttp
           FAILED DATA(commit_failed)
           REPORTED DATA(commit_reported).



          IF commit_failed IS INITIAL.
            LOOP AT commit_reported-materialdocument
                         INTO DATA(ls_suc_header_msg).
              " Check if this record has an success message
              IF ls_suc_header_msg-%msg IS NOT INITIAL.
                TRY.
                    " Extract the success message text from the message object
                    lv_msg_text = ls_suc_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    " If message extraction fails, use generic message
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
              ENDIF.
            ENDLOOP.


            response->set_status( i_code = 201 ).
            response->set_text( lv_msg_text ).
          ELSE.
            " Commit failed - process error messages at header level
            " Handle COMMIT ENTITIES Failures - Header Level Errors
            LOOP AT commit_reported-materialdocument
                 INTO DATA(ls_header_msg).
              " Check if this record has an error message
              IF ls_header_msg-%msg IS NOT INITIAL.
                TRY.
                    " Extract the error message text from the message object
                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                    " Clean up the message - remove & characters and add labels
*                    lv_formatted_msg = format_error_message( lv_msg_text ).
                  CATCH cx_root INTO lx_root.
                    " If message extraction fails, use generic message
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                " Accumulate error messages with line breaks
*            lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
                lv_error_msg =
                  |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            " Handle COMMIT ENTITIES Failures - Item Level Errors
            LOOP AT commit_reported-materialdocumentitem
                 INTO DATA(ls_item_msg).
              " Check if this item has an error message
              IF ls_item_msg-%msg IS NOT INITIAL.
                TRY.
                    " Extract the error message text
                    lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                    " Clean up the message - remove & characters and add labels
*                  lv_formatted_msg = format_error_message( lv_msg_text ).
                  CATCH cx_root INTO lx_root.
                    " If message extraction fails, use generic message
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
              ENDIF.
            ENDLOOP.

            " Set HTTP response status to 400 (Bad Request)
            response->set_status( i_code = 500 ).
            " Return accumulated error messages to client
            response->set_text( lv_error_msg ).
          ENDIF.
        ELSE.
          " MODIFY ENTITIES failed - process error messages at header and item levels
          " Handle MODIFY ENTITIES Failures - Header Level Errors
          LOOP AT commit_reported-materialdocumentitem
               INTO DATA(ls_mod_header_msg).
            " Check if this record has an error message
            IF ls_mod_header_msg-%msg IS NOT INITIAL.
              TRY.
                  " Extract the error message text
                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
                  " Clean up the message - remove & characters and add labels
*                  lv_formatted_msg = format_error_message( lv_msg_text ).
                CATCH cx_root INTO lx_root.
                  " If message extraction fails, use generic message
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              " Accumulate error messages with line breaks
*          lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
              lv_error_msg =
                |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          " Handle COMMIT ENTITIES Failures - Item Level Errors
          LOOP AT ls_create_reported-materialdocumentitem
               INTO DATA(ls_mod_item_msg).
            " Check if this item has an error message
            IF ls_mod_item_msg-%msg IS NOT INITIAL.
              TRY.
                  " Extract the error message text
                  lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
                  " Clean up the message - remove & characters and add labels
*                  lv_formatted_msg = format_error_message( lv_msg_text ).
                CATCH cx_root INTO lx_root.
                  " If message extraction fails, use generic message
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
            ENDIF.
          ENDLOOP.

          " Set HTTP response status to 400 (Bad Request)
          response->set_status( i_code = 500 ).
          " Return accumulated error messages to client
          response->set_text( lv_error_msg ).
        ENDIF.
      CATCH cx_root INTO lx_root.
        " If message extraction fails, use generic message
        lv_msg_text = lx_root->get_longtext( ).
        response->set_status( i_code = 500 ).
        response->set_text( lv_error_msg ).
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
