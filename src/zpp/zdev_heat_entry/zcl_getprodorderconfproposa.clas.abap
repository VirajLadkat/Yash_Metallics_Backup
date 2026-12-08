CLASS zcl_getprodorderconfproposa DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_http_service_extension .

  PROTECTED SECTION.

  PRIVATE SECTION.
    " Formal ABAP structure to serialize valid error messages to JSON
    TYPES: BEGIN OF ty_error_json,
             error TYPE string,
           END OF ty_error_json.

    METHODS handle_conf_proposal
      IMPORTING
        io_request  TYPE REF TO if_web_http_request
        io_response TYPE REF TO if_web_http_response
      RAISING
        cx_static_check.

    METHODS handle_gdsmvt_proposal
      IMPORTING
        io_request  TYPE REF TO if_web_http_request
        io_response TYPE REF TO if_web_http_response
      RAISING
        cx_static_check.
ENDCLASS.



CLASS ZCL_GETPRODORDERCONFPROPOSA IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    "---------------------------------------
    " Headers (CORS Protection Config)
    "---------------------------------------
    response->set_header_field( i_name = 'Access-Control-Allow-Origin'      i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Methods'     i_value = 'GET, POST, OPTIONS' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Headers'     i_value = 'Content-Type, Authorization, X-Requested-With' ).

    " Pre-flight handling for cross-origin browser validation
    IF request->get_method( ) = 'OPTIONS'.
      response->set_status( i_code = 200 ).
      response->set_text( 'CORS OK' ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lt_req_params) = request->get_form_fields( ).
        DATA(lv_action)     = VALUE #( lt_req_params[ name = 'action' ]-value OPTIONAL ).
        TRANSLATE lv_action TO LOWER CASE.

        " Route request to the appropriate action block based on URL parameter
        CASE lv_action.
          WHEN 'gdsmvt'.
            me->handle_gdsmvt_proposal( io_request = request io_response = response ).
          WHEN OTHERS.
            me->handle_conf_proposal( io_request = request io_response = response ).
        ENDCASE.

      CATCH cx_root INTO DATA(lx).
        DATA: ls_err TYPE ty_error_json.
        ls_err-error = lx->get_text( ).
        DATA(lv_err_json) = xco_cp_json=>data->from_abap( ls_err )->to_string( ).

        response->set_status( i_code = 500 ).
        response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
        response->set_text( lv_err_json ).
    ENDTRY.
  ENDMETHOD.


  METHOD handle_conf_proposal.
    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string,
          lo_msg_obj   TYPE REF TO if_message,
          ls_err_out   TYPE ty_error_json.

    DATA(req) = io_request->get_form_fields( ).

    DATA(lv_orderid)                   = VALUE #( req[ name = 'orderid' ]-value OPTIONAL ).
    DATA(lv_orderoperation)            = VALUE #( req[ name = 'orderoperation' ]-value OPTIONAL ).
    DATA(lv_sequence)                  = VALUE #( req[ name = 'sequence' ]-value OPTIONAL ).
    DATA(lv_confirmationyieldquantity) = VALUE #( req[ name = 'confirmationyieldquantity' ]-value OPTIONAL ).

    " Clean background character line leaks
    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf   IN lv_orderid WITH ''.
    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN lv_orderid WITH ''.
    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf   IN lv_orderoperation WITH ''.
    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN lv_orderoperation WITH ''.

    CONDENSE lv_orderid NO-GAPS.
    CONDENSE lv_orderoperation NO-GAPS.

    " Standardize Order ID spacing structure to 12 padded characters
    IF lv_orderid IS NOT INITIAL.
      lv_orderid = |{ lv_orderid ALPHA = IN }|.
      lv_orderid = |{ lv_orderid WIDTH = 12 ALIGN = RIGHT PAD = '0' }|.
    ENDIF.

    " Standardize Operation structure to 4 padded characters
    IF lv_orderoperation IS NOT INITIAL.
      lv_orderoperation = |{ lv_orderoperation ALPHA = IN }|.
      lv_orderoperation = |{ lv_orderoperation WIDTH = 4 ALIGN = RIGHT PAD = '0' }|.
    ENDIF.

    " Execute Confirmation Proposal Action
    READ ENTITIES OF i_productionordconfirmationtp
           ENTITY productionorderconfirmation
           EXECUTE getconfproposal
           FROM VALUE #(
                    (
                        %param-orderid                  = lv_orderid
                        %param-orderoperation           = lv_orderoperation
                        %param-sequence                 = lv_sequence
                        %param-confirmationyieldquantity = lv_confirmationyieldquantity
                    )
                )
               RESULT DATA(ls_mapped)
               FAILED DATA(ls_failed)
               REPORTED DATA(ls_reported).

    IF ls_failed IS INITIAL.
      DATA(lv_json_string) = xco_cp_json=>data->from_abap( ls_mapped )->to_string( ).
      io_response->set_status( i_code = 200 ).
      io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      io_response->set_text( lv_json_string ).
    ELSE.
      LOOP AT ls_reported-productionorderconfirmation INTO DATA(ls_header_msg).
        ASSIGN COMPONENT '%msg' OF STRUCTURE ls_header_msg TO FIELD-SYMBOL(<fs_h_msg>).
        IF <fs_h_msg> IS ASSIGNED AND <fs_h_msg> IS NOT INITIAL.
          lo_msg_obj ?= <fs_h_msg>.
          lv_msg_text = lo_msg_obj->get_text( ).
          lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }. |.
        ENDIF.
      ENDLOOP.

      LOOP AT ls_reported-prodorderconfmatldocitem INTO DATA(ls_item_msg).
        ASSIGN COMPONENT '%msg' OF STRUCTURE ls_item_msg TO FIELD-SYMBOL(<fs_i_msg>).
        IF <fs_i_msg> IS ASSIGNED AND <fs_i_msg> IS NOT INITIAL.
          lo_msg_obj ?= <fs_i_msg>.
          lv_msg_text = lo_msg_obj->get_text( ).
          lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }. |.
        ENDIF.
      ENDLOOP.

      IF lv_error_msg IS INITIAL.
        lv_error_msg = 'Validation failure occurred without message assignment.'.
      ENDIF.

      " Package into formal structured layout to serialize clean JSON variables
      ls_err_out-error = lv_error_msg.
      DATA(lv_final_err) = xco_cp_json=>data->from_abap( ls_err_out )->to_string( ).

      io_response->set_status( i_code = 400 ).
      io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      io_response->set_text( lv_final_err ).
    ENDIF.
  ENDMETHOD.


  METHOD handle_gdsmvt_proposal.
    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string,
          lo_msg_obj   TYPE REF TO if_message,
          ls_err_out   TYPE ty_error_json.

    DATA(req) = io_request->get_form_fields( ).

    DATA(lv_conf_group) = VALUE #( req[ name = 'confirmationgroup' ]-value OPTIONAL ).
    DATA(lv_yield_qty)  = VALUE #( req[ name = 'confirmationyieldquantity' ]-value OPTIONAL ).

    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>cr_lf   IN lv_conf_group WITH ''.
    REPLACE ALL OCCURRENCES OF cl_abap_char_utilities=>newline IN lv_conf_group WITH ''.
    CONDENSE lv_conf_group NO-GAPS.

    " Standardize Confirmation Group length structure to 10 padded characters
    IF lv_conf_group IS NOT INITIAL.
      lv_conf_group = |{ lv_conf_group ALPHA = IN }|.
      lv_conf_group = |{ lv_conf_group WIDTH = 10 ALIGN = RIGHT PAD = '0' }|.
    ENDIF.

    " Execute Goods Movement Proposal Action
    READ ENTITIES OF i_productionordconfirmationtp
           ENTITY productionorderconfirmation
           EXECUTE getgdsmvtproposal
           FROM VALUE #(
                    (
                        %param-confirmationgroup         = lv_conf_group
                        %param-confirmationyieldquantity = lv_yield_qty
                    )
                )
               RESULT DATA(ls_mvt_mapped)
               FAILED DATA(ls_mvt_failed)
               REPORTED DATA(ls_mvt_reported).

    IF ls_mvt_failed IS INITIAL.
      DATA(lv_json_string) = xco_cp_json=>data->from_abap( ls_mvt_mapped )->to_string( ).
      io_response->set_status( i_code = 200 ).
      io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      io_response->set_text( lv_json_string ).
    ELSE.
      LOOP AT ls_mvt_reported-productionorderconfirmation INTO DATA(ls_mvt_h_msg).
        ASSIGN COMPONENT '%msg' OF STRUCTURE ls_mvt_h_msg TO FIELD-SYMBOL(<fs_m_h_msg>).
        IF <fs_m_h_msg> IS ASSIGNED AND <fs_m_h_msg> IS NOT INITIAL.
          lo_msg_obj ?= <fs_m_h_msg>.
          lv_msg_text = lo_msg_obj->get_text( ).
          lv_error_msg = |{ lv_error_msg }Header Error: { lv_msg_text }. |.
        ENDIF.
      ENDLOOP.

      LOOP AT ls_mvt_reported-prodorderconfmatldocitem INTO DATA(ls_mvt_i_msg).
        ASSIGN COMPONENT '%msg' OF STRUCTURE ls_mvt_i_msg TO FIELD-SYMBOL(<fs_m_i_msg>).
        IF <fs_m_i_msg> IS ASSIGNED AND <fs_m_i_msg> IS NOT INITIAL.
          lo_msg_obj ?= <fs_m_i_msg>.
          lv_msg_text = lo_msg_obj->get_text( ).
          lv_error_msg = |{ lv_error_msg }Item Error: { lv_msg_text }. |.
        ENDIF.
      ENDLOOP.

      IF lv_error_msg IS INITIAL.
        lv_error_msg = 'Goods proposal transaction rejected by framework regulations.'.
      ENDIF. " <-- Corrected character termination from semicolon to a period here

      " Package error details cleanly inside JSON object fields
      ls_err_out-error = lv_error_msg.
      DATA(lv_final_err) = xco_cp_json=>data->from_abap( ls_err_out )->to_string( ).

      io_response->set_status( i_code = 400 ).
      io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      io_response->set_text( lv_final_err ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.
