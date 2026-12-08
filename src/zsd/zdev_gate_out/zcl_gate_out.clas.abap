CLASS zcl_gate_out DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_item,
        itemno       TYPE string,
        challanno    TYPE string,
        challandate  TYPE string,
        material     TYPE string,
        materialname TYPE string,
        quantity     TYPE string,
        unit         TYPE string,
      END OF ty_item,

      tt_item TYPE STANDARD TABLE OF ty_item WITH EMPTY KEY,

      BEGIN OF ty_gate_out,
        gateoutdate  TYPE string,
        challanno    TYPE string,
        challandate  TYPE string,
        supplier     TYPE string,
        suppliername TYPE string,
        gateperson   TYPE string,
        gatenumber   TYPE string,
        outtime      TYPE string,
        vehicleno    TYPE string,
        plant        TYPE string,
        companycode  TYPE string,
        remarks      TYPE string,
        item         TYPE tt_item,
      END OF ty_gate_out.

    INTERFACES: if_http_service_extension,
      if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_gate_out IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.
    DATA: ls_payload TYPE ty_gate_out.
    IF sy-sysid = 'I2G'.
      DELETE FROM zdt_gate_out.
      DELETE FROM zdt_gateout_item.
      out->write( 'Deleted' ).
    ENDIF.
  ENDMETHOD.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_timestamp TYPE timestampl.
    GET TIME STAMP FIELD lv_timestamp.
    DATA(lv_user)       = cl_abap_context_info=>get_user_technical_name( ).

    DATA: ls_payload  TYPE ty_gate_out,
          lv_msg_text TYPE string.
    DATA(lv_payload) = request->get_text( ).

    DATA: lt_gate_out_item TYPE TABLE OF zdt_gateout_item,
          ls_gate_out      TYPE zdt_gate_out.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    TRY.
        TRY.
            xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( ls_payload ) ).
          CATCH cx_root INTO DATA(lx_root).
            lv_msg_text = lx_root->get_longtext( ).
            response->set_status( i_code = 400 ).
            response->set_text( lv_msg_text ).
            RETURN.
        ENDTRY.

        DATA(lv_current_date) = cl_abap_context_info=>get_system_date( ).

        SELECT SINGLE FROM i_companycode AS cc
        INNER JOIN i_fiscalcalendardate AS cal
            ON cal~fiscalyearvariant = cc~fiscalyearvariant
        FIELDS
            cal~fiscalyear
        WHERE cc~companycode = @ls_payload-companycode
            AND cal~calendardate = @lv_current_date
        INTO @DATA(lv_fiscal_year).

        IF sy-subrc <> 0.
          lv_msg_text = 'Company Code not found or Fiscal Year configuration missing.'.
          response->set_status( i_code = 500 ).
          response->set_text( lv_msg_text ).
          RETURN.
        ENDIF.

        DATA(lv_current_yy) = lv_fiscal_year+2(2).
        DATA(lv_next_year)  = CONV i( lv_fiscal_year ) + 1.
        DATA(lv_next_str)   = CONV string( lv_next_year ).
        DATA(lv_next_yy)    = lv_next_str+2(2).
        DATA(lv_fiscal_format) = |{ lv_current_yy }-{ lv_next_yy }|.

        TRY.
            cl_numberrange_runtime=>number_get(
              EXPORTING
                nr_range_nr = '01'
                object      = 'ZNR_GAEOUT'
              IMPORTING
                number      = DATA(lv_next_number)
            ).
          CATCH cx_nr_object_not_found INTO DATA(lx_not_found).

            lv_msg_text = |Error: Number range object not found. { lx_not_found->get_text( ) }|.
            response->set_status( i_code = 500 ).
            response->set_text( lv_msg_text ).
            RETURN.
          CATCH cx_number_ranges INTO DATA(lx_ranges).

            lv_msg_text = |Error with number range configuration: { lx_ranges->get_text( ) }|.
            response->set_status( i_code = 500 ).
            response->set_text( lv_msg_text ).
            RETURN.
        ENDTRY.

        DATA(lv_num_clean) = shift_left( val = CONV string( lv_next_number ) sub = '0' ).
        lv_num_clean = condense( lv_num_clean ).

        "Formulate the final desired string format: <Plant>/OTW/<Years in the Fiscal Year>/<NumberRange>
        DATA(lv_formatted_id) = |P{ ls_payload-plant }/OTW/{ lv_fiscal_format }/{ lv_num_clean }|.
*        DATA(lv_challan) = CONV vbeln_va( ls_payload-challanno ).
        ls_gate_out-gate_out_no        = lv_formatted_id.
        ls_gate_out-gate_out_date      = ls_payload-gateoutdate.
        ls_gate_out-challan_no         = |{ ls_payload-challanno ALPHA = IN }|.
        ls_gate_out-challan_date       = ls_payload-challandate.
        ls_gate_out-supplier           = ls_payload-supplier.
        ls_gate_out-supplier_name      = ls_payload-suppliername.
        ls_gate_out-gate_person        = ls_payload-gateperson.
        ls_gate_out-gate_no            = ls_payload-gatenumber.
        ls_gate_out-out_time           = ls_payload-outtime.
        ls_gate_out-vehicle_no         = ls_payload-vehicleno.
        ls_gate_out-plant              = ls_payload-plant.
        ls_gate_out-companycode        = ls_payload-companycode.
        ls_gate_out-remarks            = ls_payload-remarks.
        ls_gate_out-createdby          = lv_user.
        ls_gate_out-createdat          = lv_timestamp.
        ls_gate_out-lastchangedby      = lv_user.
        ls_gate_out-lastchangedat      = lv_timestamp.
        ls_gate_out-locallastchangedat = lv_timestamp.

        LOOP AT ls_payload-item INTO DATA(ls_item_payload).

          APPEND VALUE #(
              gate_out_no          = lv_formatted_id
              item_no              = ls_item_payload-itemno
              challan_no           = |{ ls_item_payload-challanno ALPHA = IN }|
              challan_date         = ls_item_payload-challandate
              material             = ls_item_payload-material
              material_description = ls_item_payload-materialname
              quantity             = ls_item_payload-quantity
              base_unit            = ls_item_payload-unit
              createdby            = lv_user
              createdat            = lv_timestamp
              lastchangedby        = lv_user
              lastchangedat        = lv_timestamp
              locallastchangedat   = lv_timestamp
          ) TO lt_gate_out_item.

        ENDLOOP.

        TRY.
            INSERT zdt_gate_out FROM @ls_gate_out.

            IF lt_gate_out_item IS NOT INITIAL.
              INSERT zdt_gateout_item FROM TABLE @lt_gate_out_item.
            ENDIF.

            COMMIT WORK AND WAIT.

            response->set_status( i_code = 201 ).
            response->set_text( |Gate Out { lv_formatted_id } Saved Successfully| ).

          CATCH cx_root INTO DATA(lx_db_error).
            ROLLBACK WORK.
            response->set_status( i_code = 500 ).
            response->set_text( |Database error: { lx_db_error->get_text( ) }| ).
            RETURN.
        ENDTRY.

      CATCH cx_root INTO lx_root.
        CLEAR: lv_msg_text.
        lv_msg_text = lx_root->get_longtext( ).
        response->set_status( i_code = 500 ).
        response->set_text( lv_msg_text ).
        RETURN.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
