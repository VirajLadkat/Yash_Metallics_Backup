CLASS zcl_hs_http_send_mail DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_request,
             senderaddress   TYPE string,
             receiveraddress TYPE string,
             cc              TYPE string,
             subject         TYPE string,
             body            TYPE string,
             filename        TYPE string,
             filetype        TYPE string,
             encodeddata     TYPE string,
           END OF ty_request.

    TYPES: BEGIN OF ty_response,
             status  TYPE string,
             message TYPE string,
           END OF ty_response.

    METHODS set_response
      IMPORTING io_response TYPE REF TO if_web_http_response
                iv_code     TYPE i
                iv_status   TYPE string
                iv_message  TYPE string.
ENDCLASS.



CLASS zcl_hs_http_send_mail IMPLEMENTATION.

  METHOD if_http_service_extension~handle_request.

    DATA ls_req TYPE ty_request.

    IF request->get_method( ) <> 'POST'.
      set_response( io_response = response iv_code = 405
                    iv_status = 'E' iv_message = 'Only POST is allowed' ).
      RETURN.
    ENDIF.

    " ---- Parse JSON body (property names match case-insensitively) ----
    TRY.
        /ui2/cl_json=>deserialize(
          EXPORTING json = request->get_text( )
          CHANGING  data = ls_req ).
      CATCH cx_root.
        set_response( io_response = response iv_code = 400
                      iv_status = 'E' iv_message = 'Invalid JSON payload' ).
        RETURN.
    ENDTRY.

    " ---- Validate ----
    IF ls_req-receiveraddress IS INITIAL OR ls_req-encodeddata IS INITIAL.
      set_response( io_response = response iv_code = 400
                    iv_status = 'E'
                    iv_message = 'ReceiverAddress and EncodedData are mandatory' ).
      RETURN.
    ENDIF.

    " ---- Send mail ----
    TRY.
        DATA(lo_mail) = cl_bcs_mail_message=>create_instance( ).

        " Sender must be an address allowed in your tenant
        lo_mail->set_sender( 'donotreply@sapreauto.com' ).

        lo_mail->add_recipient( CONV #( ls_req-receiveraddress ) ).

        IF ls_req-cc IS NOT INITIAL.
          lo_mail->add_recipient( iv_address = CONV #( ls_req-cc )
                                  iv_copy    = cl_bcs_mail_message=>cc ).
        ENDIF.

        lo_mail->set_subject( CONV #( ls_req-subject ) ).

        lo_mail->set_main( cl_bcs_mail_textpart=>create_instance(
                             iv_content      = ls_req-body
                             iv_content_type = 'text/plain' ) ).

        DATA(lv_pdf)  = cl_web_http_utility=>decode_x_base64( ls_req-encodeddata ).
        DATA(lv_name) = COND string( WHEN ls_req-filename IS NOT INITIAL
                                     THEN ls_req-filename
                                     ELSE `PaymentAdvice` ).

        lo_mail->add_attachment( cl_bcs_mail_binarypart=>create_instance(
                                   iv_content      = lv_pdf
                                   iv_content_type = 'application/pdf'
                                   iv_filename     = |{ lv_name }.pdf| ) ).

        lo_mail->send( IMPORTING et_status = DATA(lt_status) ).

        " Check the per-recipient status returned by the mail API
        DATA(lv_failed) = abap_false.
        LOOP AT lt_status ASSIGNING FIELD-SYMBOL(<ls_status>).
          IF <ls_status>-status <> 'S'.
            lv_failed = abap_true.
          ENDIF.
        ENDLOOP.

        IF lv_failed = abap_true.
          set_response( io_response = response iv_code = 500
                        iv_status = 'E'
                        iv_message = 'Mail could not be queued for one or more recipients' ).
        ELSE.
          set_response( io_response = response iv_code = 200
                        iv_status = 'S' iv_message = 'Mail queued successfully' ).
        ENDIF.

      CATCH cx_bcs_mail INTO DATA(lx_mail).
        set_response( io_response = response iv_code = 500
                      iv_status = 'E' iv_message = lx_mail->get_longtext( ) ).
      CATCH cx_root INTO DATA(lx_root).
        set_response( io_response = response iv_code = 500
                      iv_status = 'E' iv_message = lx_root->get_text( ) ).
    ENDTRY.
  ENDMETHOD.


  METHOD set_response.
    DATA(ls_resp) = VALUE ty_response( status = iv_status message = iv_message ).
    io_response->set_status( i_code = iv_code ).
    io_response->set_header_field( i_name  = 'Content-Type'
                                   i_value = 'application/json' ).
    io_response->set_text( /ui2/cl_json=>serialize(
                             data        = ls_resp
                             pretty_name = /ui2/cl_json=>pretty_mode-low_case ) ).
  ENDMETHOD.

ENDCLASS.
