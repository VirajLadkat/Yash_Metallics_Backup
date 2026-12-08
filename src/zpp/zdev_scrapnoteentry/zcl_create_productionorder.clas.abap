*CLASS zcl_create_productionorder DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    INTERFACES if_http_service_extension .
*
*    TYPES: BEGIN OF ty_prd,
*
*             material               TYPE string,
*             productionplant        TYPE string,
*             manufacturingordertype TYPE string,
*             productionversion      TYPE string,
*             totalquantity          TYPE string,
*             mfgorderplannedenddate TYPE string,
*
*
*           END OF ty_prd .
*
*    DATA ls_payload TYPE ty_prd.
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS ZCL_CREATE_PRODUCTIONORDER IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Origin'
*      i_value = '*' ).
*
*    response->set_header_field(
*      i_name  = 'Access-Control-Allow-Credentials'
*      i_value = 'true' ).
*
*    DATA(lv_json) = request->get_text(  ).
*    DATA: lv_error_msg     TYPE string,
*          lv_pir_number    TYPE string,
*          lv_msg_text      TYPE string,
*          lv_formatted_msg TYPE string.
*
*    TRY.
*        xco_cp_json=>data->from_string( lv_json )->write_to( REF #( ls_payload ) ).
*      CATCH cx_root INTO DATA(lx_json_error).
*        response->set_status( 400 ).
*        response->set_text( |{ '{' }"error":"Invalid JSON payload: { lx_json_error->get_text( ) }"{ '}' }| ).
*        RETURN.
*    ENDTRY.
*
*
** query added for BaseUnit Fetch and passes to productionunit
*    SELECT SINGLE baseunit
*    FROM i_productplantbasic
*    WHERE product = @ls_payload-material
*    AND plant = @ls_payload-productionplant
*    INTO @DATA(lv_baseunit).
*
*
*    MODIFY ENTITY i_productionordertp
*              CREATE FIELDS (
*               product
*               productionplant
*               productionversion
*               productionordertype
*               orderplannedtotalqty
*               productionunit
*               orderplannedenddate
*
*               )
*              AUTO FILL CID WITH VALUE #(
*               (
**               ADD BY ME HERE ALPHA OUT / IN
*               %data-product = ls_payload-material
*               %data-productionplant = ls_payload-productionplant
*               %data-productionversion = ls_payload-productionversion
*               %data-productionordertype = ls_payload-manufacturingordertype
*               %data-orderplannedtotalqty = ls_payload-totalquantity
*               %data-productionunit = lv_baseunit
*               %data-orderplannedenddate = ls_payload-mfgorderplannedenddate
*               )
*               )
*              FAILED DATA(ls_failed)
*              REPORTED DATA(ls_reported)
*              MAPPED DATA(ls_mapped).
*
*
*
*    IF ls_failed IS INITIAL.
*      COMMIT ENTITIES BEGIN
*      RESPONSE OF i_productionordertp
*      FAILED DATA(failed_commit)
*      REPORTED DATA(reported_commit).
*
*      DATA(lv_prodorder) = COND string(
*                              WHEN lines( reported_commit-productionorder ) > 0
*                              THEN reported_commit-productionorder[ 1 ]-productionorder
*                              ELSE '' ).
*      COMMIT ENTITIES END.
*
*      DATA(lv_prodorder_out) = |{ lv_prodorder ALPHA = OUT }| .
*
*      IF failed_commit IS INITIAL.
*
*        response->set_status( i_code = 201 ).
*        response->set_text( | Production Order { lv_prodorder  } Created Successfully1 | ).
*      ELSE.
*        " Commit failed - process error messages at header level
*        " Handle COMMIT ENTITIES Failures - Header Level Errors
*        LOOP AT reported_commit-productionorder
*             INTO DATA(ls_header_msg).
*          " Check if this record has an error message
*          IF ls_header_msg-%msg IS NOT INITIAL.
*            TRY.
*                " Extract the error message text from the message object
*                lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
*                " Clean up the message - remove & characters and add labels
**                    lv_formatted_msg = format_error_message( lv_msg_text ).
*              CATCH cx_root.
*
*            ENDTRY.
*            " Accumulate error messages with line breaks
**            lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
*            lv_error_msg =
*              |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }| .
*          ENDIF.
*        ENDLOOP.
*
*        " Handle MODIFY ENTITIES Failures - Item Level Errors
*        LOOP AT reported_commit-productionorderitem
*             INTO DATA(ls_item_msg).
*          " Check if this item has an error message
*          IF ls_item_msg-%msg IS NOT INITIAL.
*            TRY.
*                " Extract the error message text
*                lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
*                " Clean up the message - remove & characters and add labels
**                  lv_formatted_msg = format_error_message( lv_msg_text ).
*              CATCH cx_root.
*                " If message extraction fails, use generic message
**                  lv_formatted_msg = 'Error occurred'.
*            ENDTRY.
*            " Get period label - convert YYYYMMDD to readable format
*            " This helps users identify which item caused the error
**          DATA(lv_period_label) = convert_period_to_label( CONV string( ls_item_msg-plndindeprqmtperiod ) ).
*            " Accumulate error messages with period information and line breaks
**          lv_error_msg = |{ lv_error_msg }Item Error (Period: { lv_period_label }):{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
*          ENDIF.
*        ENDLOOP.
*
*        " Set HTTP response status to 400 (Bad Request)
*        response->set_status( i_code = 400 ).
*        " Return accumulated error messages to client
*        response->set_text( lv_error_msg ).
*      ENDIF.
*    ELSE.
*      " MODIFY ENTITIES failed - process error messages at header and item levels
*      " Handle MODIFY ENTITIES Failures - Header Level Errors
*      LOOP AT ls_reported-productionorder
*           INTO DATA(ls_mod_header_msg).
*        " Check if this record has an error message
*        IF ls_mod_header_msg-%msg IS NOT INITIAL.
*          TRY.
*              " Extract the error message text
*              lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
*              " Clean up the message - remove & characters and add labels
**                  lv_formatted_msg = format_error_message( lv_msg_text ).
*            CATCH cx_root.
*              " If message extraction fails, use generic message
*              lv_formatted_msg = 'Error occurred'.
*          ENDTRY.
*          " Accumulate error messages with line breaks
**          lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
*          lv_error_msg =
*            |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*        ENDIF.
*      ENDLOOP.
*      " Handle MODIFY ENTITIES Failures - Item Level Errors
*      LOOP AT ls_reported-productionorderitem
*           INTO DATA(ls_item_msg1).
*        " Check if this item has an error message
*        IF ls_item_msg1-%msg IS NOT INITIAL.
*          TRY.
*              " Extract the error message text
*              lv_msg_text = ls_item_msg1-%msg->if_message~get_text( ).
*              " Clean up the message - remove & characters and add labels
**                  lv_formatted_msg = format_error_message( lv_msg_text ).
*            CATCH cx_root.
*
*          ENDTRY.
*          " Get period label - convert YYYYMMDD to readable format
*          " This helps users identify which item caused the error
**          DATA(lv_period_label) = convert_period_to_label( CONV string( ls_item_msg-plndindeprqmtperiod ) ).
*          " Accumulate error messages with period information and line breaks
**          lv_error_msg = |{ lv_error_msg }Item Error (Period: { lv_period_label }):{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
*        ENDIF.
*      ENDLOOP.
*
*
*      " Set HTTP response status to 400 (Bad Request)
*      response->set_status( i_code = 400 ).
*      " Return accumulated error messages to client
*      response->set_text( lv_error_msg ).
*    ENDIF.
*
**=======================================================
**  RELEASE ORDER LOGIC IMPLEMENTATION
**=======================================================
*    IF lv_prodorder IS NOT INITIAL.
*
*      CLEAR lv_error_msg.
*
*      MODIFY ENTITY i_productionordertp
*        EXECUTE release
*        FROM VALUE #( ( %key-productionorder             = lv_prodorder
*                         %param-ordrelispmtddsptmisgparts = abap_true ) )
*        RESULT   DATA(result_release)
*        FAILED   DATA(failed_release)
*        REPORTED DATA(reported_release).
*
*      IF failed_release IS INITIAL.
*
*        " Release staged successfully - now commit it
*        COMMIT ENTITIES
*          RESPONSE OF i_productionordertp
*            FAILED   DATA(failed_release_commit)
*            REPORTED DATA(reported_release_commit).
*
*        IF failed_release_commit IS INITIAL.
*
*          response->set_status( i_code = 201 ).
*          response->set_text(
*            |Production Order { lv_prodorder } Created and Released Successfully| ).
*
*        ELSE.
*          ROLLBACK ENTITIES.
*
*          LOOP AT reported_release_commit-productionorder INTO DATA(ls_header_msg_commit).
*            IF ls_header_msg_commit-%msg IS NOT INITIAL.
*              TRY.
*                  lv_msg_text = ls_header_msg_commit-%msg->if_message~get_text( ).
*                CATCH cx_root.
*                  lv_msg_text = 'Error occurred during release commit'.
*              ENDTRY.
*              lv_error_msg =
*                |{ lv_error_msg }Release Commit Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          response->set_status( i_code = 400 ).
*          response->set_text(
*            |Production Order { lv_prodorder   } Created but NOT Released: { lv_error_msg }| ).
*        ENDIF.
*
*      ELSE.
*        " EXECUTE release itself failed (missing parts, status not allowing release, etc.)
*        ROLLBACK ENTITIES.
*
*        LOOP AT reported_release-productionorder INTO DATA(ls_header_msg_rel).
*          IF ls_header_msg_rel-%msg IS NOT INITIAL.
*            TRY.
*                lv_msg_text = ls_header_msg_rel-%msg->if_message~get_text( ).
*              CATCH cx_root.
*                lv_msg_text = 'Error occurred during release'.
*            ENDTRY.
*            lv_error_msg =
*              |{ lv_error_msg }Release Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*          ENDIF.
*        ENDLOOP.
*
*        response->set_status( i_code = 400 ).
*        response->set_text(
*          |Production Order { lv_prodorder   } Created but NOT Released: { lv_error_msg }| ).
*      ENDIF.
*
*    ENDIF.
*
*  ENDMETHOD.
*ENDCLASS.

CLASS zcl_create_productionorder DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_prd,

             material               TYPE string,
             productionplant        TYPE string,
             manufacturingordertype TYPE string,
             productionversion      TYPE string,
             totalquantity          TYPE string,
             mfgorderplannedenddate TYPE string,


           END OF ty_prd .

    DATA ls_payload TYPE ty_prd.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CREATE_PRODUCTIONORDER IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    DATA(lv_json) = request->get_text(  ).
    DATA: lv_error_msg     TYPE string,
          lv_pir_number    TYPE string,
          lv_msg_text      TYPE string,
          lv_formatted_msg TYPE string.

    TRY.
        xco_cp_json=>data->from_string( lv_json )->write_to( REF #( ls_payload ) ).
      CATCH cx_root INTO DATA(lx_json_error).
        response->set_status( 400 ).
        response->set_text( |{ '{' }"error":"Invalid JSON payload: { lx_json_error->get_text( ) }"{ '}' }| ).
        RETURN.
    ENDTRY.


* query added for BaseUnit Fetch and passes to productionunit
    SELECT SINGLE baseunit
    FROM i_productplantbasic
    WHERE product = @ls_payload-material
    AND plant = @ls_payload-productionplant
    INTO @DATA(lv_baseunit).


    MODIFY ENTITY i_productionordertp
              CREATE FIELDS (
               product
               productionplant
               productionversion
               productionordertype
               orderplannedtotalqty
               productionunit
               orderplannedenddate

               )
              AUTO FILL CID WITH VALUE #(
               (
*               ADD BY ME HERE ALPHA OUT / IN
               %data-product = ls_payload-material
               %data-productionplant = ls_payload-productionplant
               %data-productionversion = ls_payload-productionversion
               %data-productionordertype = ls_payload-manufacturingordertype
               %data-orderplannedtotalqty = ls_payload-totalquantity
               %data-productionunit = lv_baseunit
               %data-orderplannedenddate = ls_payload-mfgorderplannedenddate
               )
               )
              FAILED DATA(ls_failed)
              REPORTED DATA(ls_reported)
              MAPPED DATA(ls_mapped).



    IF ls_failed IS INITIAL.
      COMMIT ENTITIES BEGIN
      RESPONSE OF i_productionordertp
      FAILED DATA(failed_commit)
      REPORTED DATA(reported_commit).

      DATA(lv_prodorder) = COND string(
                              WHEN lines( reported_commit-productionorder ) > 0
                              THEN reported_commit-productionorder[ 1 ]-productionorder
                              ELSE '' ).
      COMMIT ENTITIES END.

      DATA(lv_prodorder_out) = |{ lv_prodorder ALPHA = OUT }| .

      IF failed_commit IS INITIAL.

        response->set_status( i_code = 201 ).
        response->set_text( | Production Order { lv_prodorder  } Created Successfully1 | ).
      ELSE.
        " Commit failed - process error messages at header level
        " Handle COMMIT ENTITIES Failures - Header Level Errors
        LOOP AT reported_commit-productionorder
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
                lv_msg_text = 'Error occurred'.
            ENDTRY.
            " Accumulate error messages with line breaks
*            lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
            lv_error_msg =
              |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }| .
          ENDIF.
        ENDLOOP.

        " Handle MODIFY ENTITIES Failures - Item Level Errors
        LOOP AT reported_commit-productionorderitem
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
                lv_msg_text = 'Error occurred'.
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
        response->set_text( lv_error_msg ).
      ENDIF.
    ELSE.
      " MODIFY ENTITIES failed - process error messages at header and item levels
      " Handle MODIFY ENTITIES Failures - Header Level Errors
      LOOP AT ls_reported-productionorder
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
*          lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
          lv_error_msg =
            |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
        ENDIF.
      ENDLOOP.
      " Handle MODIFY ENTITIES Failures - Item Level Errors
      LOOP AT ls_reported-productionorderitem
           INTO DATA(ls_item_msg1).
        " Check if this item has an error message
        IF ls_item_msg1-%msg IS NOT INITIAL.
          TRY.
              " Extract the error message text
              lv_msg_text = ls_item_msg1-%msg->if_message~get_text( ).
              " Clean up the message - remove & characters and add labels
*                  lv_formatted_msg = format_error_message( lv_msg_text ).
            CATCH cx_root.
              " If message extraction fails, use generic message
              lv_msg_text = 'Error occurred'.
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
      response->set_text( lv_error_msg ).
    ENDIF.

*=======================================================
*  RELEASE ORDER LOGIC IMPLEMENTATION
*=======================================================
    IF lv_prodorder IS NOT INITIAL.

      CLEAR lv_error_msg.

      MODIFY ENTITY i_productionordertp
        EXECUTE release
        FROM VALUE #( ( %key-productionorder             = lv_prodorder
                         %param-ordrelispmtddsptmisgparts = abap_true ) )
        RESULT   DATA(result_release)
        FAILED   DATA(failed_release)
        REPORTED DATA(reported_release).

      IF failed_release IS INITIAL.

        " Release staged successfully - now commit it
        COMMIT ENTITIES
          RESPONSE OF i_productionordertp
            FAILED   DATA(failed_release_commit)
            REPORTED DATA(reported_release_commit).

        IF failed_release_commit IS INITIAL.

          response->set_status( i_code = 201 ).
          response->set_text(
            |Production Order { lv_prodorder } Created and Released Successfully| ).

        ELSE.
          ROLLBACK ENTITIES.

          LOOP AT reported_release_commit-productionorder INTO DATA(ls_header_msg_commit).
            IF ls_header_msg_commit-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_header_msg_commit-%msg->if_message~get_text( ).
                CATCH cx_root.
                  lv_msg_text = 'Error occurred during release commit'.
              ENDTRY.
              lv_error_msg =
                |{ lv_error_msg }Release Commit Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          response->set_status( i_code = 400 ).
          response->set_text(
            |Production Order { lv_prodorder   } Created but NOT Released: { lv_error_msg }| ).
        ENDIF.

      ELSE.
        " EXECUTE release itself failed (missing parts, status not allowing release, etc.)
        ROLLBACK ENTITIES.

        LOOP AT reported_release-productionorder INTO DATA(ls_header_msg_rel).
          IF ls_header_msg_rel-%msg IS NOT INITIAL.
            TRY.
                lv_msg_text = ls_header_msg_rel-%msg->if_message~get_text( ).
              CATCH cx_root.
                lv_msg_text = 'Error occurred during release'.
            ENDTRY.
            lv_error_msg =
              |{ lv_error_msg }Release Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
          ENDIF.
        ENDLOOP.

        response->set_status( i_code = 400 ).
        response->set_text(
          |Production Order { lv_prodorder   } Created but NOT Released: { lv_error_msg }| ).
      ENDIF.

    ENDIF.

  ENDMETHOD.
ENDCLASS.
