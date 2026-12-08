CLASS zcl_create_reservation DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    " ==================== Item structure ====================
    TYPES: BEGIN OF ty_reservation_item,
             plant                          TYPE string,
             storagelocation                TYPE string,
             material                       TYPE string,
             batch                          TYPE string,
             matlcomprequirementdate        TYPE string,
             entryunit                      TYPE string,
             resvnitmrequiredqtyinentryunit TYPE string,

             goodsmovementisallowed         TYPE string,
             remark                         TYPE string,
             technicalspecification         TYPE string,
             machine                        TYPE string,
             materialstock                  TYPE string,
           END OF ty_reservation_item.

    TYPES tt_reservation_item TYPE STANDARD TABLE OF ty_reservation_item
      WITH NON-UNIQUE KEY material plant storagelocation .

    " ==================== Header structure ====================
    TYPES: BEGIN OF ty_reservation_request,
             goodsmovementtype            TYPE string,
             resvnacctassgmtcategory      TYPE string,
             costcenter                   TYPE string,
             goodsrecipientname           TYPE string,
             reservationdate              TYPE string,
             resvnverificationcompanycode TYPE string,

*             yy1_consumption_rdh          TYPE string,
             department                   TYPE string,
             to_reservationitem           TYPE tt_reservation_item,
           END OF ty_reservation_request.

    " ==================== DB row structure for zdt_remark_tech ====================
    " NOTE: adjust field names/types below to match your ACTUAL table
    " definition (SE11 / ADT) — this is a best-guess based on prior chats.
    TYPES: BEGIN OF ty_db_row,
             reservation_document    TYPE string,
             reservation_item        TYPE string,
             dept                    TYPE string,
             material                TYPE string,
             machine                 TYPE string,
             remark                  TYPE string,
             technical_specification TYPE string,
             createdat               TYPE abp_creation_tstmpl,
             createdby               TYPE abp_creation_user,
           END OF ty_db_row.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS ZCL_CREATE_RESERVATION IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string,
          wa_req       TYPE ty_reservation_request.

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

        IF wa_req-to_reservationitem IS INITIAL.
          response->set_status( i_code = 400 ).
          response->set_text( 'No reservation items supplied' ).
          RETURN.
        ENDIF.

        DATA: lt_head  TYPE TABLE FOR CREATE i_reservationdocumenttp,
              lt_items TYPE TABLE FOR CREATE i_reservationdocumenttp\_reservationdocumentitemtp.

        DATA: ls_head   LIKE LINE OF lt_head,
              ls_items  LIKE LINE OF lt_items,
              ls_target LIKE LINE OF ls_items-%target.

        " ==================== Build header ====================
        CLEAR ls_head.
        ls_head-%cid                          = 'CID_001'.
        ls_head-goodsmovementtype             = wa_req-goodsmovementtype.
        ls_head-reservationdate               = wa_req-reservationdate.
        ls_head-costcenter                    = wa_req-costcenter.
        ls_head-resvnverificationcompanycode  = wa_req-resvnverificationcompanycode.
*        IF wa_req-yy1_consumption_rdh = 'true'.
*          ls_head-yy1_consumption_rdh = abap_true.
*        ELSE.
*          ls_head-yy1_consumption_rdh = abap_false.
*        ENDIF.
        ls_head-%control-goodsmovementtype             = cl_abap_behv=>flag_changed.
        ls_head-%control-reservationdate               = cl_abap_behv=>flag_changed.
        ls_head-%control-costcenter                    = cl_abap_behv=>flag_changed.
        ls_head-%control-resvnverificationcompanycode  = cl_abap_behv=>flag_changed.
*        ls_head-%control-yy1_consumption_rdh           = cl_abap_behv=>flag_changed.

        APPEND ls_head TO lt_head.

        " ==================== Build items ====================
        CLEAR ls_items.
        ls_items-%cid_ref = 'CID_001'.

        DATA(lv_index) = 0.
        LOOP AT wa_req-to_reservationitem INTO DATA(ls_any).
          lv_index += 1.

          CLEAR ls_target.
          ls_target-%cid                            = |CID_ITM_{ lv_index }|.
          ls_target-plant                           = ls_any-plant.
          ls_target-storagelocation                 = ls_any-storagelocation.
          ls_target-product                         = ls_any-material.
          ls_target-matlcomprequirementdate         = ls_any-matlcomprequirementdate.
          ls_target-entryunit                       = ls_any-entryunit.
          ls_target-resvnitmrequiredqtyinentryunit  = CONV menge_d( ls_any-resvnitmrequiredqtyinentryunit ).
          ls_target-goodsmovementisallowed          = abap_true.

          ls_target-%control-product                          = cl_abap_behv=>flag_changed.
          ls_target-%control-plant                             = cl_abap_behv=>flag_changed.
          ls_target-%control-storagelocation                   = cl_abap_behv=>flag_changed.
          ls_target-%control-matlcomprequirementdate           = cl_abap_behv=>flag_changed.
          ls_target-%control-entryunit                         = cl_abap_behv=>flag_changed.
          ls_target-%control-resvnitmrequiredqtyinentryunit    = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementisallowed            = cl_abap_behv=>flag_changed.

          APPEND ls_target TO ls_items-%target.
        ENDLOOP.

        APPEND ls_items TO lt_items.

        " ==================== CREATE ====================
        TRY.
            MODIFY ENTITIES OF i_reservationdocumenttp
              ENTITY reservationdocument
                CREATE FROM lt_head
              ENTITY reservationdocument
                CREATE BY \_reservationdocumentitemtp
                FROM lt_items
              MAPPED   DATA(ls_create_mapped)
              FAILED   DATA(ls_create_failed)
              REPORTED DATA(ls_create_reported).
          CATCH cx_root INTO DATA(lx_root).
            lv_msg_text = lx_root->get_longtext( ).
            IF lv_msg_text IS INITIAL.
              lv_msg_text = 'Exception raised during CREATE of I_RESERVATIONDOCUMENTTP.'.
            ENDIF.
            response->set_status( i_code = 500 ).
            response->set_text( lv_msg_text ).
            RETURN.
        ENDTRY.

        IF ls_create_failed IS NOT INITIAL.

          LOOP AT ls_create_reported-reservationdocument INTO DATA(ls_mod_header_msg).
            IF ls_mod_header_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
                CATCH cx_root.
                  lv_msg_text = 'Error occurred'.
              ENDTRY.
              lv_error_msg =
                |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-reservationdocumentitem INTO DATA(ls_mod_item_msg).
            IF ls_mod_item_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
                CATCH cx_root.
                  lv_msg_text = 'Error occurred'.
              ENDTRY.
              lv_error_msg =
                |{ lv_error_msg }Item Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          IF lv_error_msg IS INITIAL.
            lv_error_msg = |Reservation creation failed with no detailed message. | &&
                            |Check ST22/SLG1. Failed header entries: | &&
                            |{ lines( ls_create_failed-reservationdocument ) }.|.
          ENDIF.

          response->set_status( i_code = 400 ).
          response->set_text( lv_error_msg ).
          RETURN.
        ENDIF.

        " ==================== COMMIT ====================
        COMMIT ENTITIES
          RESPONSE OF i_reservationdocumenttp
          FAILED   DATA(commit_failed)
          REPORTED DATA(commit_reported).

        IF commit_failed IS NOT INITIAL.

          CLEAR lv_error_msg.

          LOOP AT commit_reported-reservationdocument INTO DATA(ls_commit_header_msg).
            IF ls_commit_header_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_commit_header_msg-%msg->if_message~get_text( ).
                CATCH cx_root.
                  lv_msg_text = 'Error occurred'.
              ENDTRY.
              lv_error_msg =
                |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT commit_reported-reservationdocumentitem INTO DATA(ls_commit_item_msg).
            IF ls_commit_item_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_commit_item_msg-%msg->if_message~get_text( ).
                CATCH cx_root.
                  lv_msg_text = 'Error occurred'.
              ENDTRY.
              lv_error_msg =
                |{ lv_error_msg }Item Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          IF lv_error_msg IS INITIAL.
            lv_error_msg = 'Failed to save reservation, with no detailed message. Check ST22/SLG1.'.
          ENDIF.

          response->set_status( i_code = 500 ).
          response->set_text( lv_error_msg ).
          RETURN.
        ENDIF.

        " ==================== Resolve Reservation number (header) ====================
        DATA: lv_resnum      TYPE rsnum,
              lv_resnum_disp TYPE string.

        READ TABLE ls_create_mapped-reservationdocument INTO DATA(ls_mapped_hdr) INDEX 1.
        IF sy-subrc = 0.
          lv_resnum = ls_mapped_hdr-reservation.
        ENDIF.

        IF lv_resnum IS INITIAL.
          READ TABLE ls_create_mapped-reservationdocumentitem INTO DATA(ls_mapped_item_fallback) INDEX 1.
          IF sy-subrc = 0.
            lv_resnum = ls_mapped_item_fallback-reservation.
          ENDIF.
        ENDIF.

        lv_resnum_disp = lv_resnum.
        SHIFT lv_resnum_disp LEFT DELETING LEADING '0'.
        IF lv_resnum_disp IS INITIAL.
          lv_resnum_disp = '0'.
        ENDIF.

        " ==================== Build & save Machine/Remark/TechSpec — SAME CALL ====================
        DATA: lt_db_rows TYPE STANDARD TABLE OF zdt_remark_tech WITH EMPTY KEY,
              ls_db_row  TYPE zdt_remark_tech.
*        DATA(lv_user)      = cl_abap_context_info=>get_user_technical_name( ).
*        DATA(lv_timestamp) = utclong_current( ).

        DATA(lv_user)      = cl_abap_context_info=>get_user_technical_name( ).
        DATA(lv_utc)        = utclong_current( ).
        DATA(lv_timestamp)  = cl_abap_tstmp=>utclong2tstmp( lv_utc ).

        LOOP AT ls_create_mapped-reservationdocumentitem INTO DATA(ls_mapped_row).

          " %cid was built as |CID_ITM_{ lv_index }|, where lv_index is the
          " 1-based position in wa_req-to_reservationitem — use it to pull
          " back Machine/Remark/TechSpec for this exact row.
          DATA(lv_cid) = ls_mapped_row-%cid.
          REPLACE 'CID_ITM_' IN lv_cid WITH ''.
          DATA(lv_orig_idx) = CONV i( lv_cid ).

          READ TABLE wa_req-to_reservationitem INTO DATA(ls_orig_item) INDEX lv_orig_idx.
          IF sy-subrc = 0.
            CLEAR ls_db_row.
            ls_db_row-reservation_document    = ls_mapped_row-reservation.
            ls_db_row-reservation_item        = ls_mapped_row-reservationitem.
            ls_db_row-dept                    = wa_req-department.
            ls_db_row-machine                 = ls_orig_item-machine.
            ls_db_row-remark                  = ls_orig_item-remark.
            ls_db_row-technical_specification = ls_orig_item-technicalspecification.

*            IF wa_req-consumption = 'true'.
*              ls_db_row-consumption = abap_true.
*            ELSE.
*              ls_db_row-consumption = abap_false.
*            ENDIF.

            ls_db_row-createdat               = lv_timestamp.
            ls_db_row-createdby               = lv_user.
            APPEND ls_db_row TO lt_db_rows.
          ENDIF.

        ENDLOOP.

        IF lt_db_rows IS NOT INITIAL.
          MODIFY zdt_remark_tech FROM TABLE @lt_db_rows.
          IF sy-subrc <> 0.
            " Reservation is already committed at this point — don't fail
            " the whole request over this side-save. Log via SLG1/CL_LOG
            " if you want visibility into failures here.
          ENDIF.
        ENDIF.

        " ==================== Success response ====================
        lv_msg_text = |Reservation { lv_resnum_disp } created successfully|.

        response->set_status( i_code = 201 ).
        response->set_text( lv_msg_text ).

      CATCH cx_root INTO DATA(lx_outer).

        lv_msg_text = lx_outer->get_text( ).

        IF lv_msg_text IS INITIAL.
          lv_msg_text = lx_outer->get_longtext( ).
        ENDIF.

        IF lv_msg_text IS INITIAL.
          lv_msg_text = 'Unknown error occurred while creating reservation.'.
        ENDIF.

        response->set_status( i_code = 500 ).
        response->set_text( lv_msg_text ).

    ENDTRY.

  ENDMETHOD.
ENDCLASS.
