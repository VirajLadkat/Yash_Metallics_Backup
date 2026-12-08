*CLASS zcl_get_reservation DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*    INTERFACES if_http_service_extension .
*
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*
*    TYPES:
*      BEGIN OF ty_out_header,
*        reservation         TYPE string,
*        company_code        TYPE string,
*        cost_center         TYPE string,
*        department          TYPE string,
*        consumption         TYPE abap_bool,
*        goods_movement_type TYPE string,
*        wbs_element         TYPE string,
*        controlling_area    TYPE string,
*        created_by          TYPE string,
*        created_by_name     TYPE string,
*        reservation_date    TYPE string,
*      END OF ty_out_header,
*
*      BEGIN OF ty_out_item,
*        line                    TYPE string,
*        created_by_name         TYPE string,
*        reservation             TYPE string,
*        reservation_item_no     TYPE string,
*        material                TYPE string,
*        plant                   TYPE string,
*        receiving_plant         TYPE string,
*        sloc                    TYPE string,
*        stor_location           TYPE string,
*        batch                   TYPE string,
*        valuation_type          TYPE string,
*        eun                     TYPE string,
*        qty_in_un_e             TYPE string,
*        del_date                TYPE string,
*        item_text               TYPE string,
*        recipient               TYPE string,
*        unloading_point         TYPE string,
*        final_issue             TYPE abap_bool,
*        movement_type           TYPE string,
*        base_unit               TYPE string,
*        requirement_qty         TYPE string,
*        withdrawal_qty          TYPE string,
*        quantity                TYPE string,
*        cost_center             TYPE string,
*        wbs_element             TYPE string,
*        company_code            TYPE string,
*        department              TYPE string,
*        consumption             TYPE abap_bool,
*        technical_specification TYPE string,
*        remark                  TYPE string,
*        machine                 TYPE string,
*        machine_plant           TYPE string,
*        ok                      TYPE abap_bool,
*        warranty                TYPE abap_bool,
*      END OF ty_out_item,
*      tt_out_item TYPE STANDARD TABLE OF ty_out_item WITH EMPTY KEY,
*
*      BEGIN OF ty_response,
*        header TYPE ty_out_header,
*        items  TYPE tt_out_item,
*      END OF ty_response .
*
*    METHODS send_error
*      IMPORTING
*        io_response TYPE REF TO  if_web_http_response
*        iv_code     TYPE i
*        iv_message  TYPE string .
*
*ENDCLASS.
*
*
*
*CLASS zcl_get_reservation IMPLEMENTATION.
*
*  METHOD if_http_service_extension~handle_request.
*
*    "-----------------------------------------------------------------
*    " 1. Reservation number from the query string
*    "    /sap/bc/http/sap/ZHS_GET_RESERVATION?reservation=1411
*    "-----------------------------------------------------------------
*    DATA(lv_reservation_ext) = request->get_form_field( i_name = 'reservation' ).
*
*    IF lv_reservation_ext IS INITIAL.
*      send_error( io_response = response
*                  iv_code     = 400
*                  iv_message  = 'Query parameter "reservation" is required' ).
*      RETURN.
*    ENDIF.
*
*    " RSNUM is a 10 digit zero-padded numeric key
*    DATA(lv_reservation) = CONV rsnum( |{ lv_reservation_ext ALPHA = IN }| ).
*
*    "-----------------------------------------------------------------
*    " 2. Header
*    "-----------------------------------------------------------------
*    SELECT SINGLE
*         head~reservation, head~resvnverificationcompanycode, head~reservationdate, head~userid,
*         head~goodsmovementtype, head~costcenter, head~wbselementinternalid, head~controllingarea,
*         head~yy1_department_rdh, head~yy1_consumption_rdh,
*         usr~personfullname AS createdbyname
*    FROM i_reservationdocumenttp AS head
*    LEFT OUTER JOIN i_businessuserbasic AS usr
*      ON usr~userid = head~userid
*    WHERE head~reservation = @lv_reservation
*    INTO @DATA(ls_header).
*
*    IF sy-subrc <> 0.
*      send_error( io_response = response
*                  iv_code     = 404
*                  iv_message  = |Reservation { lv_reservation_ext } not found| ).
*      RETURN.
*    ENDIF.
*
*    "-----------------------------------------------------------------
*    " 3. Items - only where GoodsMovementIsAllowed = 'X' (per requirement),
*    "    and skip anything already flagged for deletion.
*    "-----------------------------------------------------------------
*    SELECT reservation, reservationitem, product, plant, storagelocation, batch,
*           valuationtype, entryunit, resvnitmrequiredqtyinentryunit,
*           matlcomprequirementdate, reservationitemtext, goodsrecipientname,
*           unloadingpointname, reservationitemisfinallyissued, goodsmovementtype,
*           baseunit, resvnitmrequiredqtyinbaseunit, resvnitmwithdrawnqtyinbaseunit,
*           confdqtyforatpinbaseuom, yy1_techincalspec_res, yy1_remark_reservation_res,
*           yy1_machinesmac_res, yy1_machinesplant_res
*      FROM i_reservationdocumentitemtp
*      WHERE reservation                    = @lv_reservation
*        AND goodsmovementisallowed         = @abap_true
*        AND reservationitmismarkedfordeltn = @abap_false
*      INTO TABLE @DATA(lt_items).
*
*    IF lt_items IS INITIAL.
*      send_error( io_response = response
*                  iv_code     = 200
*                  iv_message  = |No items are open for goods movement on reservation { lv_reservation_ext }| ).
*      RETURN.
*    ENDIF.
*
*    "-----------------------------------------------------------------
*    " 4. Map to the JSON contract Panel 3 / Panel 4 expect
*    "-----------------------------------------------------------------
*    DATA(ls_out_header) = VALUE ty_out_header(
*      reservation         = |{ ls_header-reservation ALPHA = OUT }|
*      company_code        = ls_header-resvnverificationcompanycode
*      cost_center         = ls_header-costcenter
*      department          = ls_header-yy1_department_rdh
*      consumption         = ls_header-yy1_consumption_rdh
*      goods_movement_type = ls_header-goodsmovementtype
*      wbs_element         = ls_header-wbselementinternalid
*      controlling_area    = ls_header-controllingarea
*      created_by          = ls_header-userid
*      created_by_name     = ls_header-createdbyname
*      reservation_date    = |{ ls_header-reservationdate DATE = ISO }| ).
*
*    DATA(lt_out_items) = VALUE tt_out_item( ).
*    LOOP AT lt_items INTO DATA(ls_item).
*      lt_out_items = VALUE #( BASE lt_out_items
*        ( line                    = |{ ls_item-reservationitem ALPHA = OUT }|
*          reservation             = |{ ls_item-reservation ALPHA = OUT }|
*          reservation_item_no     = |{ ls_item-reservationitem ALPHA = OUT }|
*          material                = ls_item-product
*          plant                   = ls_item-plant
*          receiving_plant         = ls_item-plant
*          sloc                    = ls_item-storagelocation
*          stor_location           = ls_item-storagelocation
*          batch                   = ls_item-batch
*          valuation_type          = ls_item-valuationtype
*          eun                     = ls_item-entryunit
*          qty_in_un_e             = |{ ls_item-resvnitmrequiredqtyinentryunit }|
*          del_date                = |{ ls_item-matlcomprequirementdate DATE = ISO }|
*          item_text               = ls_item-reservationitemtext
*          recipient               = ls_item-goodsrecipientname
*          unloading_point         = ls_item-unloadingpointname
*          final_issue             = ls_item-reservationitemisfinallyissued
*          movement_type           = ls_item-goodsmovementtype
*          base_unit               = ls_item-baseunit
*          requirement_qty         = |{ ls_item-resvnitmrequiredqtyinbaseunit }|
**          requirement_qty         = |{ ls_item-resvnitmrequiredqtyinentryunit }|
*          withdrawal_qty          = |{ ls_item-resvnitmwithdrawnqtyinbaseunit }|
*          quantity                = |{ ls_item-confdqtyforatpinbaseuom }|
*          created_by_name         = ls_out_header-created_by_name
*          cost_center             = ls_out_header-cost_center
*          wbs_element             = ls_out_header-wbs_element
*          company_code            = ls_out_header-company_code
*          department              = ls_out_header-department
*          consumption             = ls_out_header-consumption
*          technical_specification = ls_item-yy1_techincalspec_res
*          remark                  = ls_item-yy1_remark_reservation_res
*          machine                 = ls_item-yy1_machinesmac_res
*          machine_plant           = ls_item-yy1_machinesplant_res
*          ok                      = abap_false
*          warranty                = abap_false ) ).
*    ENDLOOP.
*
*    DATA(ls_response) = VALUE ty_response(
*      header = ls_out_header
*      items  = lt_out_items ).
*
*    DATA(lv_json) = /ui2/cl_json=>serialize(
*                       data        = ls_response
*                       pretty_name = /ui2/cl_json=>pretty_mode-camel_case
*                       compress    = abap_true ).
*
*    response->set_status( i_code = 200 ).
*    response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
*    response->set_text( lv_json ).
*
*  ENDMETHOD.
*
*
*  METHOD send_error.
*
*    DATA(lv_json) = |\{ "error": "{ iv_message }" \}|.
*
*    io_response->set_status( i_code = iv_code ).
*    io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
*    io_response->set_text( lv_json ).
*
*  ENDMETHOD.
*
*ENDCLASS.
CLASS zcl_get_reservation DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_http_service_extension .

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_out_header,
        reservation         TYPE string,
        company_code        TYPE string,
        cost_center         TYPE string,
        department          TYPE string,
        consumption         TYPE abap_bool,
        goods_movement_type TYPE string,
        wbs_element         TYPE string,
        controlling_area    TYPE string,
        created_by          TYPE string,
        created_by_name     TYPE string,
        reservation_date    TYPE string,
      END OF ty_out_header,

      BEGIN OF ty_out_item,
        line                    TYPE string,
        created_by_name         TYPE string,
        reservation             TYPE string,
        reservation_item_no     TYPE string,
        material                TYPE string,
        plant                   TYPE string,
        receiving_plant         TYPE string,
        sloc                    TYPE string,
        stor_location           TYPE string,
        batch                   TYPE string,
        valuation_type          TYPE string,
        eun                     TYPE string,
        qty_in_un_e             TYPE string,
        del_date                TYPE string,
        item_text               TYPE string,
        recipient               TYPE string,
        unloading_point         TYPE string,
        final_issue             TYPE abap_bool,
        movement_type           TYPE string,
        base_unit               TYPE string,
        requirement_qty         TYPE string,
        withdrawal_qty          TYPE string,
        quantity                TYPE string,
        cost_center             TYPE string,
        wbs_element             TYPE string,
        company_code            TYPE string,
        department              TYPE string,
        consumption             TYPE abap_bool,
        technical_specification TYPE string,
        remark                  TYPE string,
        machine                 TYPE string,
        machine_plant           TYPE string,
        ok                      TYPE abap_bool,
        warranty                TYPE abap_bool,
      END OF ty_out_item,
      tt_out_item TYPE STANDARD TABLE OF ty_out_item WITH EMPTY KEY,

      BEGIN OF ty_response,
        header TYPE ty_out_header,
        items  TYPE tt_out_item,
      END OF ty_response .

    METHODS send_error
      IMPORTING
        io_response TYPE REF TO  if_web_http_response
        iv_code     TYPE i
        iv_message  TYPE string .

ENDCLASS.



CLASS ZCL_GET_RESERVATION IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    "-----------------------------------------------------------------
    " 1. Reservation number from the query string
    "    /sap/bc/http/sap/ZHS_GET_RESERVATION?reservation=1411
    "-----------------------------------------------------------------
    DATA(lv_reservation_ext) = request->get_form_field( i_name = 'reservation' ).

    IF lv_reservation_ext IS INITIAL.
      send_error( io_response = response
                  iv_code     = 400
                  iv_message  = 'Query parameter "reservation" is required' ).
      RETURN.
    ENDIF.

    " RSNUM is a 10 digit zero-padded numeric key
    DATA(lv_reservation) = CONV rsnum( |{ lv_reservation_ext ALPHA = IN }| ).

    "-----------------------------------------------------------------
    " 2. Header
    "-----------------------------------------------------------------
    SELECT SINGLE
         head~reservation, head~resvnverificationcompanycode, head~reservationdate, head~userid,
         head~goodsmovementtype, head~costcenter, head~wbselementinternalid, head~controllingarea,
         head~yy1_department_rdh,
*         head~yy1_consumption_rdh,
         usr~personfullname AS createdbyname
    FROM i_reservationdocumenttp AS head
    LEFT OUTER JOIN i_businessuserbasic AS usr
      ON usr~userid = head~userid
    WHERE head~reservation = @lv_reservation
    INTO @DATA(ls_header).

    IF sy-subrc <> 0.
      send_error( io_response = response
                  iv_code     = 404
                  iv_message  = |Reservation { lv_reservation_ext } not found| ).
      RETURN.
    ENDIF.

    "-----------------------------------------------------------------
    " 3. Items - only where GoodsMovementIsAllowed = 'X' (per requirement),
    "    and skip anything already flagged for deletion.
    "-----------------------------------------------------------------
    SELECT reservation, reservationitem, product, plant, storagelocation, batch,
           valuationtype, entryunit, resvnitmrequiredqtyinentryunit,
           matlcomprequirementdate, reservationitemtext, goodsrecipientname,
           unloadingpointname, reservationitemisfinallyissued, goodsmovementtype,
           baseunit, resvnitmrequiredqtyinbaseunit, resvnitmwithdrawnqtyinbaseunit,
           confdqtyforatpinbaseuom, yy1_techincalspec_res, yy1_remark_reservation_res,
           yy1_machinesmac_res, yy1_machinesplant_res
      FROM i_reservationdocumentitemtp
      WHERE reservation                    = @lv_reservation
        AND goodsmovementisallowed         = @abap_true
        AND reservationitmismarkedfordeltn = @abap_false
      INTO TABLE @DATA(lt_items).

    IF lt_items IS INITIAL.
      send_error( io_response = response
                  iv_code     = 200
                  iv_message  = |No items are open for goods movement on reservation { lv_reservation_ext }| ).
      RETURN.
    ENDIF.

    "-----------------------------------------------------------------
    " 4. Map to the JSON contract Panel 3 / Panel 4 expect
    "-----------------------------------------------------------------
    DATA(ls_out_header) = VALUE ty_out_header(
      reservation         = |{ ls_header-reservation ALPHA = OUT }|
      company_code        = ls_header-resvnverificationcompanycode
      cost_center         = ls_header-costcenter
      department          = ls_header-yy1_department_rdh
*      consumption         = ls_header-yy1_consumption_rdh
      goods_movement_type = ls_header-goodsmovementtype
      wbs_element         = ls_header-wbselementinternalid
      controlling_area    = ls_header-controllingarea
      created_by          = ls_header-userid
      created_by_name     = ls_header-createdbyname
      reservation_date    = |{ ls_header-reservationdate DATE = ISO }| ).

    DATA(lt_out_items) = VALUE tt_out_item( ).
    LOOP AT lt_items INTO DATA(ls_item).
      lt_out_items = VALUE #( BASE lt_out_items
        ( line                    = |{ ls_item-reservationitem ALPHA = OUT }|
          reservation             = |{ ls_item-reservation ALPHA = OUT }|
          reservation_item_no     = |{ ls_item-reservationitem ALPHA = OUT }|
          material                = ls_item-product
          plant                   = ls_item-plant
          receiving_plant         = ls_item-plant
          sloc                    = ls_item-storagelocation
          stor_location           = ls_item-storagelocation
          batch                   = ls_item-batch
          valuation_type          = ls_item-valuationtype
          eun                     = ls_item-entryunit
          qty_in_un_e             = |{ ls_item-resvnitmrequiredqtyinentryunit }|
          del_date                = |{ ls_item-matlcomprequirementdate DATE = ISO }|
          item_text               = ls_item-reservationitemtext
          recipient               = ls_item-goodsrecipientname
          unloading_point         = ls_item-unloadingpointname
          final_issue             = ls_item-reservationitemisfinallyissued
          movement_type           = ls_item-goodsmovementtype
          base_unit               = ls_item-baseunit
          requirement_qty         = |{ ls_item-resvnitmrequiredqtyinbaseunit }|
          withdrawal_qty          = |{ ls_item-resvnitmwithdrawnqtyinbaseunit }|
          quantity                = |{ ls_item-confdqtyforatpinbaseuom }|
          created_by_name         = ls_out_header-created_by_name
          cost_center             = ls_out_header-cost_center
          wbs_element             = ls_out_header-wbs_element
          company_code            = ls_out_header-company_code
          department              = ls_out_header-department
          consumption             = ls_out_header-consumption
          technical_specification = ls_item-yy1_techincalspec_res
          remark                  = ls_item-yy1_remark_reservation_res
          machine                 = ls_item-yy1_machinesmac_res
          machine_plant           = ls_item-yy1_machinesplant_res
          ok                      = abap_false
          warranty                = abap_false ) ).
    ENDLOOP.

    DATA(ls_response) = VALUE ty_response(
      header = ls_out_header
      items  = lt_out_items ).

    DATA(lv_json) = /ui2/cl_json=>serialize(
                       data        = ls_response
                       pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                       compress    = abap_true ).

    response->set_status( i_code = 200 ).
    response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
    response->set_text( lv_json ).

  ENDMETHOD.


  METHOD send_error.

    DATA(lv_json) = |\{ "error": "{ iv_message }" \}|.

    io_response->set_status( i_code = iv_code ).
    io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
    io_response->set_text( lv_json ).

  ENDMETHOD.
ENDCLASS.
