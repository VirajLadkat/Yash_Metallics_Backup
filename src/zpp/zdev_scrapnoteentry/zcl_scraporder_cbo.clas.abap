CLASS zcl_scraporder_cbo DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    TYPES: BEGIN OF ty_cbo,
             plant                     TYPE string,
             orderno                   TYPE string,
             date1                     TYPE string,
             material                  TYPE string,
             headermaterialdescription TYPE string,
             ordertype                 TYPE string,
             totalweightinkg           TYPE string,
             availablestock            TYPE string,
             item                      TYPE string,
             component                 TYPE string,
             componentdescription      TYPE string,
             quantity                  TYPE string,
             baseunit                  TYPE string,
             storagelocation           TYPE string,
             weight                    TYPE string,
             slipWeight                Type string,
             totalweight               TYPE string,
             remark                    TYPE string,
             orderconfirmed            TYPE abap_boolean,
             batch                     TYPE string,
           END OF ty_cbo.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_SCRAPORDER_CBO IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    DATA(lv_method) = request->get_header_field( '~request_method' ).

    IF lv_method = 'GET'.

      "=========================================================
      " GET LOGIC - now honors every filter the frontend sends
      "=========================================================
      TRY.
          DATA(lv_orderno)  = request->get_form_field( 'OrderNo' ).
          DATA(lv_plant)    = request->get_form_field( 'Plant' ).
          DATA(lv_material) = request->get_form_field( 'Material' ).
          DATA(lv_from)     = request->get_form_field( 'FromDate' ).   " expects YYYYMMDD
          DATA(lv_to)       = request->get_form_field( 'ToDate' ).     " expects YYYYMMDD
          DATA(lv_confirmed) = request->get_form_field( 'OrderConfirmed' ). " 'true'/'false'

          DATA: lt_result TYPE STANDARD TABLE OF zdt_scrapord_cbo.

          " Build range tables so we can combine any subset of filters
          DATA: lr_orderno   TYPE RANGE OF zdt_scrapord_cbo-order_no,
                lr_plant     TYPE RANGE OF zdt_scrapord_cbo-plant,
                lr_material  TYPE RANGE OF zdt_scrapord_cbo-material,
                lr_date      TYPE RANGE OF zdt_scrapord_cbo-date1,
                lr_confirmed TYPE RANGE OF zdt_scrapord_cbo-order_confirmed.

          IF lv_orderno IS NOT INITIAL.
            lr_orderno = VALUE #( ( sign = 'I' option = 'EQ' low = lv_orderno ) ).
          ENDIF.

          IF lv_plant IS NOT INITIAL.
            lr_plant = VALUE #( ( sign = 'I' option = 'EQ' low = lv_plant ) ).
          ENDIF.

          IF lv_material IS NOT INITIAL.
            lr_material = VALUE #( ( sign = 'I' option = 'EQ' low = lv_material ) ).
          ENDIF.

          IF lv_from IS NOT INITIAL AND lv_to IS NOT INITIAL.
            lr_date = VALUE #( ( sign = 'I' option = 'BT' low = lv_from high = lv_to ) ).
          ELSEIF lv_from IS NOT INITIAL.
            lr_date = VALUE #( ( sign = 'I' option = 'GE' low = lv_from ) ).
          ELSEIF lv_to IS NOT INITIAL.
            lr_date = VALUE #( ( sign = 'I' option = 'LE' low = lv_to ) ).
          ENDIF.

          IF lv_confirmed IS NOT INITIAL.
            DATA(lv_confirmed_flag) = COND abap_boolean(
              WHEN to_lower( lv_confirmed ) = 'true' THEN abap_true ELSE abap_false ).
            lr_confirmed = VALUE #( ( sign = 'I' option = 'EQ' low = lv_confirmed_flag ) ).
          ENDIF.

          SELECT * FROM zdt_scrapord_cbo
            WHERE order_no        IN @lr_orderno
              AND plant           IN @lr_plant
              AND material        IN @lr_material
              AND date1           IN @lr_date
              AND order_confirmed IN @lr_confirmed
            INTO TABLE @lt_result
            UP TO 500 ROWS.

          DATA: lt_json TYPE STANDARD TABLE OF ty_cbo.

          LOOP AT lt_result INTO DATA(ls_row).
            APPEND VALUE #(
              plant                = ls_row-plant
*              ADD BY ME HERE ALPHA OUT
              orderno               = ls_row-order_no
              date1                 = ls_row-date1
              material              = ls_row-material
              totalweightinkg       = ls_row-total_weight_in_kg
              slipweight            = ls_row-slip_weight
              availablestock        = ls_row-available_stock
              ordertype             = ls_row-order_type
              headermaterialdescription  = ls_row-header_material_desc
              item                  = ls_row-item
              component             = ls_row-component
              componentdescription  = ls_row-component_description
              quantity              = ls_row-component_quantity
              baseunit              = ls_row-base_unit
              storagelocation       = ls_row-storage_location
              weight                = ls_row-weight
              totalweight           = ls_row-total_weight
              remark                = ls_row-remark
              orderconfirmed        = ls_row-order_confirmed
              batch                 = ls_row-batch
            ) TO lt_json.
          ENDLOOP.

          DATA(lv_json) = /ui2/cl_json=>serialize(
                             data        = lt_json
                             pretty_name = /ui2/cl_json=>pretty_mode-none ).

          DATA(lv_response) = |\{ "results": { lv_json } \}|.

          response->set_status( i_code = 200 ).
          response->set_text( lv_response ).

        CATCH cx_root INTO DATA(lx_get_error).
          response->set_status( i_code = 500 ).
          response->set_text( lx_get_error->get_text( ) ).
      ENDTRY.

    ELSEIF lv_method = 'PATCH'.

      "=========================================================
      " PATCH LOGIC - Confirm all rows for an OrderNo
      "=========================================================
      TRY.
          DATA(lv_body_patch) = request->get_text( ).

          TYPES: BEGIN OF ty_confirm_req,
                   orderno TYPE string,
                 END OF ty_confirm_req.

          DATA: ls_confirm_req TYPE ty_confirm_req.

          xco_cp_json=>data->from_string( lv_body_patch )->write_to( REF #( ls_confirm_req ) ).

          IF ls_confirm_req-orderno IS INITIAL.
            response->set_status( i_code = 400 ).
            response->set_text( 'OrderNo is required' ).
            RETURN.
          ENDIF.

          DATA: lv_ts TYPE abp_locinst_lastchange_tstmpl.
          GET TIME STAMP FIELD lv_ts.

          UPDATE zdt_scrapord_cbo
             SET order_confirmed = @abap_true,
                 lastchangedby    = @sy-uname,
                 lastchangedat    = @lv_ts
           WHERE order_no = @ls_confirm_req-orderno.

          IF sy-subrc = 0.
            COMMIT WORK.
            response->set_status( i_code = 200 ).
*            ADD BY ME HERE ALPHA OUT
            response->set_text( |Order { ls_confirm_req-orderno  } confirmed successfully| ).
          ELSE.
            response->set_status( i_code = 404 ).
*            ADD BY ME HERE ALPHA OUT
            response->set_text( |No rows found for Order { ls_confirm_req-orderno }| ).
          ENDIF.

        CATCH cx_root INTO DATA(lx_patch_error).
          response->set_status( i_code = 500 ).
          response->set_text( lx_patch_error->get_text( ) ).
      ENDTRY.

    ELSE.

      "=========================================================
      " POST LOGIC (unchanged - already working)
      "=========================================================
      TRY.
          DATA(lv_body) = request->get_text( ).

          DATA: ls_req TYPE ty_cbo.

          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_req ) ).

          DATA: ls_parent TYPE zdt_scrapord_cbo.

          ls_parent-client                = sy-mandt.
          ls_parent-plant                 = ls_req-plant.
*          ADD BY ME HERE ALPHA OUT
          ls_parent-order_no              = ls_req-orderno.
          ls_parent-header_material_desc  = ls_req-headermaterialdescription.
          ls_parent-order_type            = ls_req-ordertype.
          ls_parent-order_no              =  ls_req-orderno.
          ls_parent-date1                 = ls_req-date1.
          ls_parent-material              = ls_req-material.
          ls_parent-total_weight_in_kg    = ls_req-totalweightinkg.
          ls_parent-slip_weight           = ls_req-slipweight.
          ls_parent-available_stock       = ls_req-availablestock.
          ls_parent-item                  = ls_req-item.
          ls_parent-component             = ls_req-component.
          ls_parent-component_description = ls_req-componentdescription.
          ls_parent-component_quantity    = ls_req-quantity.
          ls_parent-base_unit             = ls_req-baseunit.
          ls_parent-storage_location      = ls_req-storagelocation.
          ls_parent-weight                = ls_req-weight.
          ls_parent-total_weight          = ls_req-totalweight.
          ls_parent-remark                = ls_req-remark.
          ls_parent-batch                 = ls_req-batch.

          ls_parent-createdby = sy-uname.
          GET TIME STAMP FIELD ls_parent-createdat.

          MODIFY zdt_scrapord_cbo FROM @ls_parent.

          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save data' ).
            RETURN.
          ENDIF.

          COMMIT WORK.

          response->set_status( i_code = 201 ).
*          ADD BY ME HERE ALPHA OUT
          response->set_text( |Production Order { ls_req-orderno } Saved Successfully| ).

        CATCH cx_root INTO DATA(lx_error).
          response->set_status( i_code = 500 ).
          response->set_text( lx_error->get_text( ) ).
      ENDTRY.

    ENDIF.

  ENDMETHOD.
ENDCLASS.
