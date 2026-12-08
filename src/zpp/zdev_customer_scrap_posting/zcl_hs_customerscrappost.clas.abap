CLASS zcl_hs_customerscrappost DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_response,
             materialdocument TYPE mblnr,
             inspectionlot    TYPE string,
             message          TYPE string,
           END OF ty_response.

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
             inspectionlot                TYPE string,

           END OF ty_heat_no_child.

    TYPES tt_heat_no_child TYPE STANDARD TABLE OF ty_heat_no_child
      WITH NON-UNIQUE KEY material plant storagelocation batch.


    TYPES: BEGIN OF ty_heat_no_details,
             goodsmovementcode       TYPE string,
             postingdate             TYPE string,
             documentdate            TYPE string,
             scenario                TYPE string,   " NEW: 'CUSTOMER_RETURN', 'REWORK', 'SCRAP'
             to_materialdocumentitem TYPE tt_heat_no_child,
           END OF ty_heat_no_details.


    CLASS-DATA:
      lv_cid     TYPE abp_behv_cid,
      i_responce TYPE TABLE OF string.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_CUSTOMERSCRAPPOST IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg     TYPE string,
          lv_pir_number    TYPE string,
          lv_msg_text      TYPE string,
          lv_formatted_msg TYPE string,
          lv_cbo_success   TYPE abap_bool.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(body)  = request->get_text(  ).
    DATA: wa_req TYPE ty_heat_no_details .
    xco_cp_json=>data->from_string( body )->write_to( REF #(  wa_req ) ).



    MODIFY ENTITIES OF i_materialdocumenttp
                ENTITY materialdocument
                CREATE FROM VALUE #( ( %cid                                 = 'My%CID_1'
                                       goodsmovementcode                    =  wa_req-goodsmovementcode
                                       postingdate                          =  wa_req-postingdate
                                       documentdate                         =  wa_req-documentdate
                                       %control-goodsmovementcode           = cl_abap_behv=>flag_changed
                                       %control-postingdate                 = cl_abap_behv=>flag_changed
                                       %control-documentdate                = cl_abap_behv=>flag_changed

                                   ) )

*
                ENTITY materialdocument
                CREATE BY \_materialdocumentitem
                FROM VALUE #( (
                                %cid_ref = 'My%CID_1'
                                %target = VALUE #( FOR any IN wa_req-to_materialdocumentitem  INDEX INTO i  (  %cid   = |My%CID_{ i }_001|
                                                     material                              = |{ any-material ALPHA = IN }|
                                                     plant                                 = any-plant
                                                     storagelocation                       = any-storagelocation
                                                     batch                                 = any-batch
                                                     issuingorreceivingstorageloc          = any-issuingorreceivingstorageloc
                                                     goodsmovementtype                     = any-goodsmovementtype
                                                     quantityinentryunit                   = CONV menge_d( any-quantityinentryunit )
                                                     entryunit                             = any-entryunit
                                                     manufacturingorder                    = any-manufacturingorder
                                                     salesorder                            = any-salesorder
                                                     salesorderitem                        = any-salesorderitem
                                                     materialdocumentitemtext              = any-materialdocumentitemtext
                                                     goodsmovementrefdoctype               = any-goodsmovementrefdoctype
                                                     iscompletelydelivered                 = any-iscompletelydelivered
                                                     specialstockidfgsalesorder            = any-specialstockidfgsalesorder

                                                     %control-material                     = cl_abap_behv=>flag_changed
                                                     %control-plant                        = cl_abap_behv=>flag_changed
                                                     %control-storagelocation              = cl_abap_behv=>flag_changed
                                                     %control-batch                        = cl_abap_behv=>flag_changed
                                                     %control-issuingorreceivingstorageloc = cl_abap_behv=>flag_changed
                                                     %control-goodsmovementtype            = cl_abap_behv=>flag_changed
                                                     %control-quantityinentryunit          = cl_abap_behv=>flag_changed
                                                     %control-entryunit                    = cl_abap_behv=>flag_changed
                                                     %control-manufacturingorder           = cl_abap_behv=>flag_changed
                                                     %control-salesorder                   = cl_abap_behv=>flag_changed
                                                     %control-materialdocumentitemtext     = cl_abap_behv=>flag_changed
                                                     %control-goodsmovementrefdoctype      = cl_abap_behv=>flag_changed
                                                     %control-iscompletelydelivered        = cl_abap_behv=>flag_changed
                                                     %control-specialstockidfgsalesorder   = cl_abap_behv=>flag_changed
                                                                                                      ) ) ) )
                MAPPED   DATA(ls_create_mapped)
                FAILED   DATA(ls_create_failed)
                REPORTED DATA(ls_create_reported).

    IF ls_create_failed IS INITIAL.
      COMMIT ENTITIES
       RESPONSE OF i_materialdocumenttp
       FAILED DATA(commit_failed)
       REPORTED DATA(commit_reported).


      IF commit_failed IS INITIAL.

        LOOP AT commit_reported-materialdocument
                     INTO DATA(ls_header_msg1).
          " Check if this record has an error message
          IF ls_header_msg1-%msg IS NOT INITIAL.
            TRY.
                " Extract the error message text from the message object
                lv_msg_text = ls_header_msg1-%msg->if_message~get_text( ).
                " Clean up the message - remove & characters and add labels
*                    lv_formatted_msg = format_error_message( lv_msg_text ).
              CATCH cx_root.
                " If message extraction fails, use generic message
*                    lv_formatted_msg = 'Error occurred'.
            ENDTRY.
            " Accumulate error messages with line breaks
*            lv_error_msg = |{ lv_error_msg }:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
          ENDIF.
        ENDLOOP.
        "Convert ABAP structure to JSON
*        DATA(lv_json_string) = xco_cp_json=>data->from_abap( ls_create_mapped )->to_string( ).
*        DATA(lv_json) = |\{ "MaterialDocument": "{ lv_json_string }", "Message": "Material Document Created Successfully" \}|.
        DATA: lv_matdoc TYPE mblnr,
              lv_mjahr  TYPE mjahr.

        " ls_create_mapped-materialdocument gives you the generated key(s)
        LOOP AT commit_reported-materialdocument INTO DATA(ls_mapped_doc).
          lv_matdoc = ls_mapped_doc-materialdocument.
          lv_mjahr  = ls_mapped_doc-materialdocumentyear.
        ENDLOOP.

        SELECT inspectionlot, materialdocument, plant, material
  FROM zi_inspectionlot
  WHERE materialdocument     = @lv_matdoc
    AND materialdocumentyear = @lv_mjahr
  INTO TABLE @DATA(lt_lot_result).

*        DATA(ls_response) = VALUE ty_response(
*   materialdocument = lv_matdoc
*   inspectionlot    = COND #( WHEN lt_lot_result IS NOT INITIAL
*                               THEN lt_lot_result[ 1 ]-inspectionlot
*                               ELSE '' )
*   message          = lv_msg_text
* ).

        DATA(ls_response) = VALUE ty_response(
          materialdocument = lv_matdoc
          inspectionlot    = COND #(
                                WHEN wa_req-to_materialdocumentitem[ 1 ]-inspectionlot IS NOT INITIAL
                                THEN wa_req-to_materialdocumentitem[ 1 ]-inspectionlot
                                WHEN lt_lot_result IS NOT INITIAL
                                THEN lt_lot_result[ 1 ]-inspectionlot
                                ELSE ''
                             )
          message          = lv_msg_text
        ).
        ls_response = VALUE ty_response(
  materialdocument = lv_matdoc
  inspectionlot    = COND #( WHEN lt_lot_result IS NOT INITIAL
                              THEN lt_lot_result[ 1 ]-inspectionlot
                              ELSE '' )
  message          = lv_msg_text
).

        DATA: lv_cbo_msg TYPE string.

        CASE wa_req-scenario.

          WHEN 'CUSTOMER_RETURN'.
            DATA(ls_custreturn_req) = VALUE zcl_hs_customerreturn=>ty_custreturn_request(
              salesdocument     = wa_req-to_materialdocumentitem[ 1 ]-salesorder
              salesdocumentitem = wa_req-to_materialdocumentitem[ 1 ]-salesorderitem
              inspectionlot     = ls_response-inspectionlot
              plant             = wa_req-to_materialdocumentitem[ 1 ]-plant
              product           = wa_req-to_materialdocumentitem[ 1 ]-material
              orderquantity     = wa_req-to_materialdocumentitem[ 1 ]-quantityinentryunit
              storagelocation   = wa_req-to_materialdocumentitem[ 1 ]-storagelocation
              materialdocument  = lv_matdoc
            ).
            lv_cbo_msg = zcl_hs_customerreturn=>save_customer_return(
              EXPORTING is_request = ls_custreturn_req
              IMPORTING ev_success = lv_cbo_success ).

          WHEN 'REWORK'.
            DATA(ls_rework_req) = VALUE zcl_hs_rework=>ty_reworkprod_request(
              plant            = wa_req-to_materialdocumentitem[ 1 ]-plant
              productionorder  = wa_req-to_materialdocumentitem[ 1 ]-manufacturingorder
              inspectionlot    = wa_req-to_materialdocumentitem[ 1 ]-inspectionlot
              product          = wa_req-to_materialdocumentitem[ 1 ]-material
              reworkqty        = wa_req-to_materialdocumentitem[ 1 ]-quantityinentryunit
              uom              = wa_req-to_materialdocumentitem[ 1 ]-entryunit
              storageloc       = wa_req-to_materialdocumentitem[ 1 ]-storagelocation
              reworkdate       = wa_req-postingdate
              materialdocument = lv_matdoc
            ).
            lv_cbo_msg = zcl_hs_rework=>save_rework(
              EXPORTING is_request = ls_rework_req
              IMPORTING ev_success = lv_cbo_success ).

          WHEN 'SCRAP'.
            DATA(ls_scrap_req) = VALUE zcl_stock_to_unstock=>ty_cbo_request(
              inspectionlot    = ls_response-inspectionlot
              materialdocument = lv_matdoc
              scrapquantity    = wa_req-to_materialdocumentitem[ 1 ]-quantityinentryunit
            ).
            lv_cbo_msg = zcl_stock_to_unstock=>save_stock_to_unstock(
              EXPORTING is_request = ls_scrap_req
              IMPORTING ev_success = lv_cbo_success ).

          WHEN OTHERS.
            lv_cbo_success = abap_false.
            lv_cbo_msg     = |Unknown scenario: { wa_req-scenario }|.

        ENDCASE.

        IF lv_cbo_success = abap_false.
          ls_response-message = |{ ls_response-message } (Warning: CBO save failed - { lv_cbo_msg })|.
        ELSE.
          ls_response-message = |{ ls_response-message } { lv_cbo_msg }|.
        ENDIF.

        DATA(lv_json) = xco_cp_json=>data->from_abap( ls_response )->to_string( ).
        response->set_status( i_code = 201 ).
        response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        response->set_text( lv_json ).

*        response->set_status( i_code = 201 ).
*        response->set_header_field( i_name  = 'Content-Type' i_value = 'application/json' ).
*        response->set_text( lv_msg_text ).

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
              CATCH cx_root.
                " If message extraction fails, use generic message
*                    lv_formatted_msg = 'Error occurred'.
            ENDTRY.
            " Accumulate error messages with line breaks
            lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
          ENDIF.
        ENDLOOP.

        " Handle MODIFY ENTITIES Failures - Item Level Errors
        LOOP AT commit_reported-materialdocumentitem
             INTO DATA(ls_item_msg).
          " Check if this item has an error message
          IF ls_item_msg-%msg IS NOT INITIAL.
            TRY.
                " Extract the error message text
                lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                " Clean up the message - remove & characters and add labels
*                  lv_formatted_msg = format_error_message( lv_msg_text ).
              CATCH cx_root.
                " If message extraction fails, use generic message
*                  lv_formatted_msg = 'Error occurred'.
            ENDTRY.
            " Get period label - convert YYYYMMDD to readable format
            " This helps users identify which item caused the error
*          DATA(lv_period_label) = convert_period_to_label( CONV string( ls_item_msg-plndindeprqmtperiod ) ).
            " Accumulate error messages with period information and line breaks
*          lv_error_msg = |{ lv_error_msg }Item Error (Period: { lv_period_label }):{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
          ENDIF.
        ENDLOOP.

        " Set HTTP response status to 400 (Bad Request)
        response->set_status( i_code = 400 ).
        " Return accumulated error messages to client
        response->set_text( lv_msg_text ).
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
            CATCH cx_root.
              " If message extraction fails, use generic message
              lv_formatted_msg = 'Error occurred'.
          ENDTRY.
          " Accumulate error messages with line breaks
          lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
        ENDIF.
      ENDLOOP.



      " Set HTTP response status to 400 (Bad Request)
      response->set_status( i_code = 400 ).
      " Return accumulated error messages to client
      response->set_text( lv_error_msg ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
