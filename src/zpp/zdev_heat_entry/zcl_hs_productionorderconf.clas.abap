CLASS zcl_hs_productionorderconf DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_prodord_items,
             confirmationgroup   TYPE string,
             orderid             TYPE string,
             material            TYPE string,
             plant               TYPE string,
             storagelocation     TYPE string,
             goodsmovementtype   TYPE string,
             entryunit           TYPE string,
             quantityinentryunit TYPE string,
             batch               TYPE string,
             reservation         TYPE string,
             reservationitem     TYPE string,
           END OF ty_prodord_items.

    TYPES: ty_prodord_items_tt TYPE STANDARD TABLE OF ty_prodord_items
                               WITH NON-UNIQUE DEFAULT KEY.

    TYPES: BEGIN OF ty_production_order,
             orderid                    TYPE string,
             sequence                   TYPE string,
             orderoperation             TYPE string,
             confirmationyieldquantity  TYPE string,
             ordersuboperation          TYPE string,
             confirmationunit           TYPE string,
             confirmationunitisocode    TYPE string,
             confirmationunitsapcode    TYPE string,
             confirmationscrapquantity  TYPE string,
             confirmationreworkquantity TYPE string,
             postingdate                TYPE string,

             opworkquantityunit1        TYPE string,
             workquantityunit1isocode   TYPE string,
             workquantityunit1sapcode   TYPE string,
             opconfirmedworkquantity1   TYPE string,

             opworkquantityunit2        TYPE string,
             workquantityunit2isocode   TYPE string,
             workquantityunit2sapcode   TYPE string,
             opconfirmedworkquantity2   TYPE string,

             opworkquantityunit3        TYPE string,
             workquantityunit3isocode   TYPE string,
             workquantityunit3sapcode   TYPE string,
             opconfirmedworkquantity3   TYPE string,

             opworkquantityunit4        TYPE string,
             workquantityunit4isocode   TYPE string,
             workquantityunit4sapcode   TYPE string,
             opconfirmedworkquantity4   TYPE string,

             opworkquantityunit5        TYPE string,
             workquantityunit5isocode   TYPE string,
             workquantityunit5sapcode   TYPE string,
             opconfirmedworkquantity5   TYPE string,

             opworkquantityunit6        TYPE string,
             workquantityunit6isocode   TYPE string,
             workquantityunit6sapcode   TYPE string,
             opconfirmedworkquantity6   TYPE string,

             yy1_shift1_cfm             TYPE string,
             confirmationentrydate      TYPE string,
             yy1_actualproddate_cfm     TYPE string,
             yy1_actualprodcotime1_cfm  TYPE string,
             yy1_username_cfm           TYPE string,

             finalconfirmationtype      TYPE string,

             to_prodordconfmatldocitm   TYPE ty_prodord_items_tt,
           END OF ty_production_order.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_PRODUCTIONORDERCONF IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg TYPE string,
          lv_msg_text  TYPE string.

    "---------------------------------------
    " Headers (CORS)
    "---------------------------------------
    response->set_header_field(
      i_name  = 'Access-Control-Allow-Origin'
      i_value = '*' ).

    response->set_header_field(
      i_name  = 'Access-Control-Allow-Credentials'
      i_value = 'true' ).

    TRY.

        DATA(lv_body) = request->get_text( ).

        DATA: ls_req TYPE ty_production_order.

        xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

        DATA(lv_orderid) = |{ ls_req-orderid ALPHA = IN }|.

        "---------------------------------------
        " Header + Item deep create (declarative tables)
        "---------------------------------------
        DATA: lt_header TYPE TABLE FOR CREATE i_productionordconfirmationtp,
              lt_item   TYPE TABLE FOR CREATE i_productionordconfirmationtp\_prodnordconfmatldocitm.

        DATA: ls_header LIKE LINE OF lt_header,
              ls_item   LIKE LINE OF lt_item,
              ls_target LIKE LINE OF ls_item-%target.

        " header
        CLEAR ls_header.
        ls_header-%cid                              = 'My%CID_1'.
        ls_header-orderid                           = lv_orderid.
        ls_header-sequence                          = ls_req-sequence.
        ls_header-orderoperation                    = ls_req-orderoperation.
        ls_header-confirmationyieldquantity         = ls_req-confirmationyieldquantity.
        ls_header-ordersuboperation                 = ls_req-ordersuboperation.
        ls_header-confirmationunit                  = ls_req-confirmationunit.
        ls_header-confirmationunitisocode           = ls_req-confirmationunitisocode.
        ls_header-confirmationunitsapcode           = ls_req-confirmationunitsapcode.
        ls_header-confirmationscrapquantity         = ls_req-confirmationscrapquantity.
        ls_header-confirmationreworkquantity        = ls_req-confirmationreworkquantity.
        ls_header-postingdate                       = ls_req-postingdate.

        ls_header-opworkquantityunit1               = ls_req-opworkquantityunit1.
        ls_header-workquantityunit1isocode          = ls_req-workquantityunit1isocode.
        ls_header-workquantityunit1sapcode          = ls_req-workquantityunit1sapcode.
        ls_header-opconfirmedworkquantity1          = ls_req-opconfirmedworkquantity1.

        ls_header-opworkquantityunit2               = ls_req-opworkquantityunit2.
        ls_header-workquantityunit2isocode          = ls_req-workquantityunit2isocode.
        ls_header-workquantityunit2sapcode          = ls_req-workquantityunit2sapcode.
        ls_header-opconfirmedworkquantity2          = ls_req-opconfirmedworkquantity2.

        ls_header-opworkquantityunit3               = ls_req-opworkquantityunit3.
        ls_header-workquantityunit3isocode          = ls_req-workquantityunit3isocode.
        ls_header-workquantityunit3sapcode          = ls_req-workquantityunit3sapcode.
        ls_header-opconfirmedworkquantity3          = ls_req-opconfirmedworkquantity3.

        ls_header-opworkquantityunit4               = ls_req-opworkquantityunit4.
        ls_header-workquantityunit4isocode          = ls_req-workquantityunit4isocode.
        ls_header-workquantityunit4sapcode          = ls_req-workquantityunit4sapcode.
        ls_header-opconfirmedworkquantity4          = ls_req-opconfirmedworkquantity4.

        ls_header-opworkquantityunit5               = ls_req-opworkquantityunit5.
        ls_header-workquantityunit5isocode          = ls_req-workquantityunit5isocode.
        ls_header-workquantityunit5sapcode          = ls_req-workquantityunit5sapcode.
        ls_header-opconfirmedworkquantity5          = ls_req-opconfirmedworkquantity5.

        ls_header-opworkquantityunit6               = ls_req-opworkquantityunit6.
        ls_header-workquantityunit6isocode          = ls_req-workquantityunit6isocode.
        ls_header-workquantityunit6sapcode          = ls_req-workquantityunit6sapcode.
        ls_header-opconfirmedworkquantity6          = ls_req-opconfirmedworkquantity6.

*        ls_header-yy1_shift_cfm                     = ls_req-yy1_shift1_cfm.
        ls_header-confirmationentrydate             = ls_req-confirmationentrydate.
*        ls_header-yy1_actualprodtime_cfm            = ls_req-yy1_actualproddate_cfm.
*        ls_header-yy1_actualproddate_cfm            = ls_req-yy1_actualprodcotime1_cfm.
*        ls_header-yy1_username_cfm                  = ls_req-yy1_username_cfm.

        ls_header-finalconfirmationtype             = ls_req-finalconfirmationtype.

        " %control flags
        ls_header-%control-orderid                          = cl_abap_behv=>flag_changed.
        ls_header-%control-sequence                         = cl_abap_behv=>flag_changed.
        ls_header-%control-orderoperation                   = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationyieldquantity        = cl_abap_behv=>flag_changed.
        ls_header-%control-ordersuboperation                = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationunit                 = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationunitisocode          = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationunitsapcode          = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationscrapquantity        = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationreworkquantity       = cl_abap_behv=>flag_changed.
        ls_header-%control-postingdate                      = cl_abap_behv=>flag_changed.

        ls_header-%control-opworkquantityunit1              = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit1isocode         = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit1sapcode         = cl_abap_behv=>flag_changed.
        ls_header-%control-opconfirmedworkquantity1         = cl_abap_behv=>flag_changed.

        ls_header-%control-opworkquantityunit2              = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit2isocode         = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit2sapcode         = cl_abap_behv=>flag_changed.
        ls_header-%control-opconfirmedworkquantity2         = cl_abap_behv=>flag_changed.

        ls_header-%control-opworkquantityunit3              = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit3isocode         = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit3sapcode         = cl_abap_behv=>flag_changed.
        ls_header-%control-opconfirmedworkquantity3         = cl_abap_behv=>flag_changed.

        ls_header-%control-opworkquantityunit4              = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit4isocode         = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit4sapcode         = cl_abap_behv=>flag_changed.
        ls_header-%control-opconfirmedworkquantity4         = cl_abap_behv=>flag_changed.

        ls_header-%control-opworkquantityunit5              = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit5isocode         = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit5sapcode         = cl_abap_behv=>flag_changed.
        ls_header-%control-opconfirmedworkquantity5         = cl_abap_behv=>flag_changed.

        ls_header-%control-opworkquantityunit6              = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit6isocode         = cl_abap_behv=>flag_changed.
        ls_header-%control-workquantityunit6sapcode         = cl_abap_behv=>flag_changed.
        ls_header-%control-opconfirmedworkquantity6         = cl_abap_behv=>flag_changed.

*        ls_header-%control-yy1_shift_cfm                    = cl_abap_behv=>flag_changed.
        ls_header-%control-confirmationentrydate            = cl_abap_behv=>flag_changed.
*        ls_header-%control-yy1_actualproddate_cfm           = cl_abap_behv=>flag_changed.
*        ls_header-%control-yy1_actualprodtime_cfm           = cl_abap_behv=>flag_changed.
*        ls_header-%control-yy1_username_cfm                 = cl_abap_behv=>flag_changed.

        ls_header-%control-finalconfirmationtype            = cl_abap_behv=>flag_changed.

        APPEND ls_header TO lt_header.

        " items - deep create
        CLEAR ls_item.
        ls_item-%cid_ref = 'My%CID_1'.

        DATA(lv_index) = 0.
        LOOP AT ls_req-to_prodordconfmatldocitm INTO DATA(ls_any).
          lv_index += 1.

          CLEAR ls_target.
          ls_target-%cid                  = |My%CID_{ lv_index }_001|.
          ls_target-confirmationgroup     = ls_any-confirmationgroup.
          ls_target-orderid               = |{ ls_any-orderid ALPHA = IN }|.
          ls_target-material              = |{ ls_any-material ALPHA = IN }|.
          ls_target-plant                 = ls_any-plant.
          ls_target-storagelocation       = ls_any-storagelocation.
          ls_target-goodsmovementtype     = ls_any-goodsmovementtype.
          ls_target-entryunit             = ls_any-entryunit.
          ls_target-quantityinentryunit   = CONV menge_d( ls_any-quantityinentryunit ).
          ls_target-batch                 = ls_any-batch.
          ls_target-reservation           = ls_any-reservation.
          ls_target-reservationitem       = ls_any-reservationitem.

          ls_target-%control-confirmationgroup   = cl_abap_behv=>flag_changed.
          ls_target-%control-orderid             = cl_abap_behv=>flag_changed.
          ls_target-%control-material            = cl_abap_behv=>flag_changed.
          ls_target-%control-plant               = cl_abap_behv=>flag_changed.
          ls_target-%control-storagelocation     = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsmovementtype   = cl_abap_behv=>flag_changed.
          ls_target-%control-entryunit           = cl_abap_behv=>flag_changed.
          ls_target-%control-quantityinentryunit = cl_abap_behv=>flag_changed.
          ls_target-%control-batch               = cl_abap_behv=>flag_changed.
          ls_target-%control-reservation         = cl_abap_behv=>flag_changed.
          ls_target-%control-reservationitem     = cl_abap_behv=>flag_changed.

          APPEND ls_target TO ls_item-%target.
        ENDLOOP.

        APPEND ls_item TO lt_item.

        MODIFY ENTITIES OF i_productionordconfirmationtp
          ENTITY productionorderconfirmation
            CREATE FROM lt_header
          ENTITY productionorderconfirmation
            CREATE BY \_prodnordconfmatldocitm
            FROM lt_item

          MAPPED   DATA(ls_create_mapped)
          FAILED   DATA(ls_create_failed)
          REPORTED DATA(ls_create_reported).

        IF ls_create_failed IS INITIAL.

          COMMIT ENTITIES
            RESPONSE OF i_productionordconfirmationtp
            FAILED   DATA(commit_failed)
            REPORTED DATA(commit_reported).

          IF commit_failed IS INITIAL.

            response->set_status( i_code = 201 ).
            response->set_text( |Production Order Confirmation Created Successfully| ).

          ELSE.

            " Commit failed - header level errors
            LOOP AT commit_reported-productionorderconfirmation
                 INTO DATA(ls_header_msg).
              IF ls_header_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root.
                    lv_msg_text = 'Error occurred'.
                ENDTRY.
                lv_error_msg =
                  |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            " Commit failed - item level errors
            LOOP AT commit_reported-prodorderconfmatldocitem
                 INTO DATA(ls_item_msg).
              IF ls_item_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                  CATCH cx_root.
                    lv_msg_text = 'Error occurred'.
                ENDTRY.
                lv_error_msg =
                  |{ lv_error_msg }Item Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            response->set_status( i_code = 400 ).
            response->set_text( lv_error_msg ).

          ENDIF.

        ELSE.

          " MODIFY ENTITIES failed - header level errors
          LOOP AT ls_create_reported-productionorderconfirmation
               INTO DATA(ls_mod_header_msg).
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

          " MODIFY ENTITIES failed - item level errors
          LOOP AT ls_create_reported-prodorderconfmatldocitem
               INTO DATA(ls_mod_item_msg).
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

          response->set_status( i_code = 400 ).
          response->set_text( lv_error_msg ).

        ENDIF.

      CATCH cx_root INTO DATA(lx_root).
        response->set_status( i_code = 500 ).
        response->set_text( |Unexpected error: { lx_root->get_text( ) }| ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
