CLASS zcl_delete_reservation_doc DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_reservation_delete,

             reservation TYPE string,

           END OF ty_reservation_delete.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_DELETE_RESERVATION_DOC IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string,
          wa_req       TYPE ty_reservation_delete.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
    response->set_header_field( i_name = 'Content-Type' i_value = 'text/plain; charset=utf-8' ).

    " GET is only used by the frontend to fetch an X-CSRF-Token before the real POST.
    IF request->get_header_field( '~request_method' ) = 'GET'.
      response->set_status( i_code = 200 ).
      response->set_text( 'CSRF token issued' ).
      RETURN.
    ENDIF.

    DATA(lv_body) = request->get_text( ).

    TRY.
        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( wa_req ) ).
      CATCH cx_root INTO DATA(lx_json).
        lv_msg_text = lx_json->get_longtext( ).
        IF lv_msg_text IS INITIAL.
          lv_msg_text = 'Invalid JSON payload received by ZHS_CREATE_RESERVATION.'.
        ENDIF.
        response->set_status( i_code = 400 ).
        response->set_text( lv_msg_text ).
        RETURN.
    ENDTRY.

    IF wa_req-reservation IS INITIAL.
      response->set_status( i_code = 400 ).
      response->set_text( 'No reservation deleted' ).
      RETURN.
    ENDIF.

    DATA: lt_head  TYPE TABLE FOR DELETE i_reservationdocumenttp.
    DATA: ls_head   LIKE LINE OF lt_head.

    " ==================== Build header ====================
    CLEAR ls_head.

    ls_head-%tky-reservation = wa_req-reservation.

    APPEND ls_head TO lt_head.

    TRY.
        MODIFY ENTITIES OF i_reservationdocumenttp
          ENTITY reservationdocument
          DELETE FROM lt_head
          FAILED DATA(ls_delete_failed)
          REPORTED DATA(ls_delete_reported).
      CATCH cx_root INTO DATA(lx_root).
        lv_msg_text = lx_root->get_longtext( ).
        IF lv_msg_text IS INITIAL.
          lv_msg_text = 'Exception raised during DELETE of I_RESERVATIONDOCUMENTTP.'.
        ENDIF.
        response->set_status( i_code = 500 ).
        response->set_text( lv_msg_text ).
        RETURN.
    ENDTRY.



    IF ls_delete_failed IS NOT INITIAL.

      response->set_status( i_code = '400' ).
      response->set_text( |DELETE FAILED RESERVATION { wa_req-reservation }| ).

      RETURN.
    ENDIF.

    COMMIT ENTITIES
     RESPONSE OF i_reservationdocumenttp
     FAILED DATA(ls_commit_failed)
     REPORTED DATA(ls_commit_reported).

    IF ls_commit_failed IS NOT INITIAL.
      CLEAR lv_msg_text.
      LOOP AT ls_commit_reported-reservationdocument INTO DATA(ls_commit_reported_line).
        IF ls_commit_reported_line-%msg IS BOUND.
          lv_msg_text = ls_commit_reported_line-%msg->if_message~get_text( ).
          EXIT.
        ENDIF.
      ENDLOOP.

      IF lv_msg_text IS INITIAL.
        lv_msg_text = 'Commit failed while deleting reservation'.
      ENDIF.

      response->set_status( i_code = 500 ).
      response->set_text( lv_msg_text ).
      RETURN.
    ENDIF.

    response->set_status( i_code = 200 ).
    response->set_text( |Reservation { wa_req-reservation } deleted successfully| ).

  ENDMETHOD.
ENDCLASS.
