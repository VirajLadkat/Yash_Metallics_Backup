*  --------------------------------- Working Code consumption true or false   -----------------------------------------------------------
*CLASS zcl_get_machinewise_data DEFINITION
*  PUBLIC
*  FINAL
*  CREATE PUBLIC.
*
*  PUBLIC SECTION.
*    INTERFACES if_http_service_extension.
*
*    TYPES: BEGIN OF ty_result,
*             reservation            TYPE i_reservationdocumentitemtp-reservation,
*             reservationitem        TYPE i_reservationdocumentitemtp-reservationitem,
*             reservationdate        TYPE i_reservationdocumenttp-reservationdate,
*             createdbyuser          TYPE i_reservationdocumenttp-userid,
*             createdbyusername      TYPE i_businessuserbasic-personfullname,
*             material               TYPE i_reservationdocumentitemtp-product,
*             materialname           TYPE i_reservationdocumentitemtp-reservationitemtext,
*             uom                    TYPE i_reservationdocumentitemtp-entryunit,
*             quantity               TYPE i_reservationdocumentitemtp-resvnitmrequiredqtyinentryunit,
*             stock                  TYPE p LENGTH 13 DECIMALS 3,
*             machinename            TYPE i_reservationdocumentitemtp-yy1_machinesmac_res,
*             technicalspecification TYPE i_reservationdocumentitemtp-yy1_techincalspec_res,
*             remark                 TYPE i_reservationdocumentitemtp-yy1_remark_reservation_res,
*             plant                  TYPE i_reservationdocumentitemtp-plant,
*           END OF ty_result,
*           ty_result_tab  TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY,
*           tt_reservation TYPE RANGE OF i_reservationdocumentitemtp-reservation.
*
*    CLASS-METHODS get_data
*      IMPORTING it_reservation   TYPE tt_reservation
*      RETURNING VALUE(rt_result) TYPE ty_result_tab.
*
*ENDCLASS.
*
*
*CLASS zcl_get_machinewise_data IMPLEMENTATION.
*
*  METHOD if_http_service_extension~handle_request.
*
*    DATA(lt_fields) = request->get_form_fields( ).
*    READ TABLE lt_fields INTO DATA(ls_field) WITH KEY name = 'reservation'.
*
*    IF sy-subrc <> 0.
*      response->set_status( i_code = 400 ).
*      response->set_text( `Missing reservation parameter` ).
*      RETURN.
*    ENDIF.
*
*    DATA(lt_reservation_str) = VALUE string_table( ).
*    SPLIT ls_field-value AT ',' INTO TABLE lt_reservation_str.
*
*    DATA(lt_reservation) = VALUE tt_reservation(
*      FOR lv_res IN lt_reservation_str
*      ( sign = 'I' option = 'EQ' low = CONV i_reservationdocumentitemtp-reservation( lv_res ) ) ).
*
*    SELECT reservation
*      FROM i_reservationdocumentitemtp
*      WHERE reservation IN @lt_reservation
*      INTO TABLE @DATA(lt_exists).
*
*    IF lt_exists IS INITIAL.
*      response->set_status( i_code = 404 ).
*      response->set_text( `None of the selected reservations were found` ).
*      RETURN.
*    ENDIF.
*
*    DATA(lt_result) = get_data( lt_reservation ).
*
*    IF lt_result IS INITIAL.
*      response->set_status( i_code = 422 ).
*      response->set_text( `None of the selected reservations have items marked for Consumption` ).
*      RETURN.
*    ENDIF.
*
*    response->set_text(
*      /ui2/cl_json=>serialize( data        = lt_result
*                                pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) ).
*    response->set_status( i_code = 200 ).
*
*  ENDMETHOD.
*
*
*  METHOD get_data.
*
*    SELECT item~reservation,
*           item~reservationitem,
*           head~reservationdate,
*           head~userid                          AS createdbyuser,
*           usr~personfullname                   AS createdbyusername,
*           item~product                         AS material,
*           item~reservationitemtext             AS materialname,
*           item~entryunit                       AS uom,
*           item~resvnitmrequiredqtyinentryunit  AS quantity,
*           item~yy1_machinesmac_res             AS machinename,
*           item~yy1_techincalspec_res           AS technicalspecification,
*           item~yy1_remark_reservation_res      AS remark,
*           item~plant                           AS plant
*      FROM i_reservationdocumentitemtp AS item
*      LEFT OUTER JOIN i_reservationdocumenttp AS head
*        ON head~reservation = item~reservation
*      LEFT OUTER JOIN i_businessuserbasic AS usr
*        ON usr~userid = head~userid
*      WHERE item~reservation IN @it_reservation
*        AND head~yy1_consumption_rdh = 'X'
*      INTO CORRESPONDING FIELDS OF TABLE @rt_result.
*
*    IF rt_result IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    LOOP AT rt_result ASSIGNING FIELD-SYMBOL(<row>).
*
*      SELECT SINGLE materialstock
*        FROM zi_reservation_items
*        WHERE material = @<row>-material
*          AND plant     = @<row>-plant
*        INTO @<row>-stock.
*
*    ENDLOOP.
*
*  ENDMETHOD.
*
*ENDCLASS.

CLASS zcl_get_machinewise_data DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_http_service_extension.

    TYPES: BEGIN OF ty_result,
             reservation             TYPE i_reservationdocumentitemtp-reservation,
             reservationitem         TYPE i_reservationdocumentitemtp-reservationitem,
             reservationdate         TYPE i_reservationdocumenttp-reservationdate,
             createdbyuser           TYPE i_reservationdocumenttp-userid,
             createdbyusername       TYPE i_businessuserbasic-personfullname,
             material                TYPE i_reservationdocumentitemtp-product,
             productdescription      TYPE i_productdescription-productdescription,
             materialname            TYPE i_reservationdocumentitemtp-reservationitemtext,
             uom                     TYPE i_reservationdocumentitemtp-entryunit,
             quantity                TYPE i_reservationdocumentitemtp-resvnitmrequiredqtyinentryunit,
             stock                   TYPE p LENGTH 13 DECIMALS 3,
             machinename             TYPE i_reservationdocumentitemtp-yy1_machinesmac_res,
             technicalspecification  TYPE i_reservationdocumentitemtp-yy1_techincalspec_res,
             remark                  TYPE i_reservationdocumentitemtp-yy1_remark_reservation_res,
             plant                   TYPE i_reservationdocumentitemtp-plant,
             matlcomprequirementdate TYPE i_reservationdocumentitemtp-matlcomprequirementdate,
           END OF ty_result,
           ty_result_tab  TYPE STANDARD TABLE OF ty_result WITH EMPTY KEY,
           tt_reservation TYPE RANGE OF i_reservationdocumentitemtp-reservation.

    CLASS-METHODS get_data
      IMPORTING it_reservation   TYPE tt_reservation
      RETURNING VALUE(rt_result) TYPE ty_result_tab.

ENDCLASS.



CLASS ZCL_GET_MACHINEWISE_DATA IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA(lt_fields) = request->get_form_fields( ).
    READ TABLE lt_fields INTO DATA(ls_field) WITH KEY name = 'reservation'.

    IF sy-subrc <> 0.
      response->set_status( i_code = 400 ).
      response->set_text( `Missing reservation parameter` ).
      RETURN.
    ENDIF.

    DATA(lt_reservation_str) = VALUE string_table( ).
    SPLIT ls_field-value AT ',' INTO TABLE lt_reservation_str.

    DATA(lt_reservation) = VALUE tt_reservation(
      FOR lv_res IN lt_reservation_str
      ( sign = 'I' option = 'EQ' low = CONV i_reservationdocumentitemtp-reservation( lv_res ) ) ).

    SELECT reservation
      FROM i_reservationdocumentitemtp
      WHERE reservation IN @lt_reservation
      INTO TABLE @DATA(lt_exists).

    IF lt_exists IS INITIAL.
      response->set_status( i_code = 404 ).
      response->set_text( `None of the selected reservations were found` ).
      RETURN.
    ENDIF.

    DATA(lt_result) = get_data( lt_reservation ).

    IF lt_result IS INITIAL.
      response->set_status( i_code = 404 ).
      response->set_text( `No items found for the selected reservation(s)` ).
      RETURN.
    ENDIF.

    response->set_text(
      /ui2/cl_json=>serialize( data        = lt_result
                                pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) ).
    response->set_status( i_code = 200 ).

  ENDMETHOD.


  METHOD get_data.

    SELECT item~reservation,
           item~reservationitem,
           head~reservationdate,
           head~userid                          AS createdbyuser,
           usr~personfullname                   AS createdbyusername,
           item~product                         AS material,
           item~reservationitemtext             AS materialname,
           prd~productdescription               AS productdescription,
           item~entryunit                       AS uom,
           item~resvnitmrequiredqtyinentryunit  AS quantity,
           item~yy1_machinesmac_res             AS machinename,
           item~yy1_techincalspec_res           AS technicalspecification,
           item~yy1_remark_reservation_res      AS remark,
           item~matlcomprequirementdate         AS matlcomprequirementdate,
           item~plant                           AS plant
      FROM i_reservationdocumentitemtp AS item
      LEFT OUTER JOIN i_reservationdocumenttp AS head
        ON head~reservation = item~reservation
      LEFT OUTER JOIN i_businessuserbasic AS usr
        ON usr~userid = head~userid
      LEFT OUTER JOIN I_PRODUCTDESCRIPTION AS PRD
        ON  prd~product  = item~product
        AND PRD~Language = @SY-langu
      WHERE item~reservation IN @it_reservation
      INTO CORRESPONDING FIELDS OF TABLE @rt_result.

    IF rt_result IS INITIAL.
      RETURN.
    ENDIF.

    LOOP AT rt_result ASSIGNING FIELD-SYMBOL(<row>).

      SELECT SINGLE materialstock
        FROM zi_reservation_items
        WHERE material = @<row>-material
          AND plant     = @<row>-plant
        INTO @<row>-stock.

    ENDLOOP.

  ENDMETHOD.
ENDCLASS.
