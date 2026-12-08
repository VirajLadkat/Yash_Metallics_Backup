CLASS zcl_get_material_document DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    INTERFACES if_http_service_extension .

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_out_item,
        line                 TYPE string,
        materialdocument     TYPE string,
        materialdocumentyear TYPE string,
        materialdocumentitem TYPE string,
        material             TYPE string,
        plant                TYPE string,
        sloc                 TYPE string,
        cost_center          TYPE string,
        movement_type        TYPE string,
        reservation          TYPE string,
        reservation_item_no  TYPE string,
        qty_in_un_e          TYPE string,
        eun                  TYPE string,
      END OF ty_out_item,
      tt_out_item TYPE STANDARD TABLE OF ty_out_item WITH EMPTY KEY,

      BEGIN OF ty_response,
        items TYPE tt_out_item,
      END OF ty_response .

    METHODS send_error
      IMPORTING
        io_response TYPE REF TO if_web_http_response
        iv_code     TYPE i
        iv_message  TYPE string .

ENDCLASS.



CLASS ZCL_GET_MATERIAL_DOCUMENT IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    "-----------------------------------------------------------------
    " 1. Material document number (and optional year) from the query string
    "    /sap/bc/http/sap/ZHS_GET_MATERIAL_DOCUMENT?materialdocument=4900001940
    "-----------------------------------------------------------------
    DATA(lt_request) = request->get_form_fields( ).

    DATA(lv_matdoc_ext) = VALUE #( lt_request[ name = 'materialdocument' ]-value OPTIONAL ).

    IF lv_matdoc_ext IS INITIAL.
      send_error( io_response = response
                  iv_code     = 400
                  iv_message  = 'Query parameter "materialdocument" is required' ).
      RETURN.
    ENDIF.

    DATA(lv_matdoc) = CONV mblnr( |{ lv_matdoc_ext ALPHA = IN }| ).

    DATA(lv_year_ext) = VALUE #( lt_request[ name = 'materialdocumentyear' ]-value OPTIONAL ).
    DATA(lv_matdocyear) = COND mjahr( WHEN lv_year_ext IS NOT INITIAL
                                       THEN lv_year_ext
                                       ELSE sy-datum(4) ).

    "-----------------------------------------------------------------
    " 2. Items for that document/year
    "-----------------------------------------------------------------
    SELECT materialdocument, materialdocumentyear, materialdocumentitem, material, plant,
           storagelocation, costcenter, goodsmovementtype, reservation, reservationitem,
           quantityinentryunit, entryunit
      FROM i_materialdocumentitemtp
      WHERE materialdocument     = @lv_matdoc
        AND materialdocumentyear = @lv_matdocyear
      ORDER BY materialdocumentitem
      INTO TABLE @DATA(lt_item).

    IF lt_item IS INITIAL.
      send_error( io_response = response
                  iv_code     = 404
                  iv_message  = |Material document { lv_matdoc_ext } (year { lv_matdocyear }) not found or has no items| ).
      RETURN.
    ENDIF.

    "-----------------------------------------------------------------
    " 3. Map to the JSON contract the Items table expects
    "-----------------------------------------------------------------
    DATA(lt_out_item) = VALUE tt_out_item( ).
    DATA(lv_index) = 0.
    LOOP AT lt_item INTO DATA(ls_item).
      lv_index += 1.
      lt_out_item = VALUE #( BASE lt_out_item
        ( line                  = |{ lv_index }|
          materialdocument      = |{ ls_item-materialdocument ALPHA = OUT }|
          materialdocumentyear  = ls_item-materialdocumentyear
          materialdocumentitem  = |{ ls_item-materialdocumentitem ALPHA = OUT }|
          material              = |{ ls_item-material ALPHA = OUT }|
          plant                 = ls_item-plant
          sloc                  = ls_item-storagelocation
          cost_center           = |{ ls_item-costcenter ALPHA = OUT }|
          movement_type         = ls_item-goodsmovementtype
          reservation           = |{ ls_item-reservation ALPHA = OUT }|
          reservation_item_no   = |{ ls_item-reservationitem ALPHA = OUT }|
          qty_in_un_e           = |{ ls_item-quantityinentryunit }|
          eun                   = ls_item-entryunit ) ).
    ENDLOOP.

    DATA(ls_response) = VALUE ty_response( items = lt_out_item ).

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
