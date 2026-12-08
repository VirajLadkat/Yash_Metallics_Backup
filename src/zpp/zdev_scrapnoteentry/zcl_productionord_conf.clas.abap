CLASS zcl_productionord_conf DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_conf,
             orderid                   TYPE string,
             sequence                  TYPE string,
             orderoperation            TYPE string,
             confirmationyieldquantity TYPE string,
           END OF ty_conf.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_PRODUCTIONORD_CONF IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string,
          wa_payload   TYPE ty_conf.                            "<< fixed: local, not class-level

    TRY.
        DATA(lv_json) = request->get_text( ).

        TRY.
            xco_cp_json=>data->from_string( lv_json )->write_to( REF #( wa_payload ) ).
          CATCH cx_root INTO DATA(lx_json_error).
            response->set_status( 400 ).
            response->set_text( |{ '{' }"error":"Invalid JSON payload: { lx_json_error->get_text( ) }"{ '}' }| ).
            RETURN.
        ENDTRY.

        IF wa_payload-orderid IS INITIAL OR wa_payload-confirmationyieldquantity IS INITIAL.
          response->set_status( 400 ).
          response->set_text( |{ '{' }"error":"orderid and confirmationyieldquantity are required"{ '}' }| ).
          RETURN.
        ENDIF.

        DATA: lt_confirmation TYPE TABLE FOR CREATE i_productionordconfirmationtp.
        DATA: ls_confirmation LIKE LINE OF lt_confirmation.

        CLEAR ls_confirmation.
        ls_confirmation-%cid                      = 'ConfCID_1'.
*       ADD BY ME HERE ALPHA IN
        ls_confirmation-orderid                   =  |{ wa_payload-orderid ALPHA = IN }| .
        ls_confirmation-orderoperation            = wa_payload-orderoperation.
        ls_confirmation-sequence                  = |{ wa_payload-sequence ALPHA = IN }|.
        ls_confirmation-confirmationyieldquantity = CONV #( wa_payload-confirmationyieldquantity ).

        ls_confirmation-%control-orderid                   = cl_abap_behv=>flag_changed.
        ls_confirmation-%control-orderoperation            = cl_abap_behv=>flag_changed.
        ls_confirmation-%control-sequence                  = cl_abap_behv=>flag_changed.
        ls_confirmation-%control-confirmationyieldquantity = cl_abap_behv=>flag_changed.

        APPEND ls_confirmation TO lt_confirmation.

        TRY.
            MODIFY ENTITIES OF i_productionordconfirmationtp
              ENTITY productionorderconfirmation
                CREATE FROM lt_confirmation
              MAPPED   DATA(ls_create_mapped)
              FAILED   DATA(ls_create_failed)
              REPORTED DATA(ls_create_reported).
          CATCH cx_root INTO DATA(lx_root).
            response->set_status( i_code = 500 ).
            response->set_text( |Unexpected error: { lx_root->get_text( ) }| ).
            RETURN.
        ENDTRY.

        IF ls_create_failed IS INITIAL.

          COMMIT ENTITIES
            RESPONSE OF i_productionordconfirmationtp
            FAILED   DATA(commit_failed)
            REPORTED DATA(commit_reported).

          IF commit_failed IS INITIAL.

            " NOTE: %pid is only populated for framework-generated GUID keys.
            " Confirmation objects use a system-assigned confirmation counter instead -
            " inspect ls_mapped_conf in the debugger / ADT to get its real field name
            " (something like CONFIRMATIONCOUNTER) and swap it in below.
            DATA(lv_ref) = ''.
            READ TABLE ls_create_mapped-productionorderconfirmation INTO DATA(ls_mapped_conf) INDEX 1.
            IF sy-subrc = 0.
              lv_ref = ls_mapped_conf-%pid.  " placeholder - replace with the real key field once confirmed
            ENDIF.

            response->set_status( i_code = 201 ).
*            ADD BY ME HERE ALPHA OUT
            response->set_text( |Production Order { wa_payload-orderid  } Confirmation created successfully. Ref: { lv_ref }| ).

          ELSE.
            LOOP AT commit_reported-productionorderconfirmation INTO DATA(ls_header_msg).
              IF ls_header_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root.
                    lv_msg_text = 'Error occurred during commit'.
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Commit Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            response->set_status( i_code = 500 ).
            response->set_text( lv_error_msg ).
          ENDIF.

        ELSE.
          LOOP AT ls_create_reported-productionorderconfirmation INTO DATA(ls_mod_msg).
            IF ls_mod_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_msg-%msg->if_message~get_text( ).
                CATCH cx_root.
                  lv_msg_text = 'Error occurred during create'.
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Create Error: { lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          response->set_status( i_code = 400 ).
          response->set_text( lv_error_msg ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_outer).
        response->set_status( i_code = 500 ).
        response->set_text( |Unexpected error: { lx_outer->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
