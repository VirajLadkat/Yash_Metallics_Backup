CLASS zcl_hs_capacityplanning DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_capacityplanning,
             srno            TYPE string,
             plant           TYPE string,
             workcenter      TYPE string,
             material        TYPE string,
             operation       TYPE string,
             operationtext   TYPE string,
             workcentergroup TYPE string,
             manualmachine   TYPE string,
             rbcell          TYPE string,
           END OF ty_capacityplanning.

    TYPES: BEGIN OF ty_capacitywd,
             srno        TYPE string,
             month1      TYPE string,
             year1       TYPE string,
             workingdays TYPE string,
           END OF ty_capacitywd.

    TYPES: BEGIN OF ty_bom_item,
             bill_of_material_component     TYPE string,
             bill_of_material_item_quantity TYPE string,
             b_o_m_header_quantity_primary  TYPE string,
           END OF ty_bom_item,
           tt_bom_item TYPE STANDARD TABLE OF ty_bom_item WITH EMPTY KEY.

    TYPES: BEGIN OF ty_d,
             results TYPE tt_bom_item,
           END OF ty_d.

    TYPES: BEGIN OF ty_api_resp,
             d TYPE ty_d,
           END OF ty_api_resp.

    TYPES: BEGIN OF ty_out_item,
             component TYPE string,
             base      TYPE string,
             quantity  TYPE string,
           END OF ty_out_item,
           tt_out_item TYPE STANDARD TABLE OF ty_out_item WITH EMPTY KEY.

    TYPES: BEGIN OF ty_out,
             value TYPE tt_out_item,
             error TYPE string,
           END OF ty_out.


    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
    METHODS explode_bom
      IMPORTING io_response TYPE REF TO if_web_http_response
                iv_material TYPE string
                iv_plant    TYPE string
                iv_date     TYPE string
                iv_quantity TYPE string.
ENDCLASS.



CLASS zcl_hs_capacityplanning IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_error_msg TYPE string.
    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    TRY.
        DATA(lv_body) = request->get_text( ).
        DATA(lt_req) = request->get_form_fields( ).
        DATA(lv_type) = VALUE #( lt_req[ name = 'type' ]-value OPTIONAL ).

*======================================================
*           TABLE: ZDT_CAPACITYPLANNING
*======================================================
        IF lv_type = 'PLANNING'.
          DATA: ls_capacityplanning TYPE ty_capacityplanning.
          DATA: ls_capacityplanning1 TYPE zdt_capacityplan.

          CLEAR: ls_capacityplanning, ls_capacityplanning1.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_capacityplanning ) ).
          SELECT MAX( srno ) FROM zdt_capacityplan INTO @DATA(lv_srno).
          IF lv_srno IS INITIAL.
            lv_srno = 1.
          ELSE.
            lv_srno += 1.
          ENDIF.

          ls_capacityplanning1-client               = sy-mandt.
          ls_capacityplanning1-srno                 = lv_srno.
          ls_capacityplanning1-plant                = ls_capacityplanning-plant.
          ls_capacityplanning1-workcenter           = ls_capacityplanning-workcenter.
          ls_capacityplanning1-material             = ls_capacityplanning-material.
          ls_capacityplanning1-operation            = ls_capacityplanning-operation.
          ls_capacityplanning1-operationtext        = ls_capacityplanning-operationtext.
          ls_capacityplanning1-workcentergroup      = ls_capacityplanning-workcentergroup.
          ls_capacityplanning1-manualmachine        = ls_capacityplanning-manualmachine.
          ls_capacityplanning1-rbcell               = ls_capacityplanning-rbcell.
          ls_capacityplanning1-createdby            = sy-uname.
          GET TIME STAMP FIELD ls_capacityplanning1-createdat.

*======================================================
*          SAVE CAPACITY PLANNING
*======================================================
          INSERT zdt_capacityplan FROM @ls_capacityplanning1.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to Capacity Planning Table').
            RETURN.
          ENDIF.






*======================================================
*           TABLE: ZDT_CAPACITYWD
*======================================================
        ELSEIF lv_type = 'WORKINGDAYS'.
          DATA: ls_capacitywd TYPE ty_capacitywd.
          DATA: ls_capacitywd1 TYPE zdt_capacitywd.

          CLEAR: ls_capacitywd, ls_capacitywd1.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_capacitywd ) ).
          SELECT MAX( srno ) FROM zdt_capacitywd INTO @DATA(lv_srno1).
          IF lv_srno1 IS INITIAL.
            lv_srno1 = 1.
          ELSE.
            lv_srno1 += 1.
          ENDIF.

          ls_capacitywd1-client           = sy-mandt.
          ls_capacitywd1-srno             = lv_srno1.
          ls_capacitywd1-month1           = ls_capacitywd-month1.
          ls_capacitywd1-year1            = ls_capacitywd-year1.
          ls_capacitywd1-workingdays      = ls_capacitywd-workingdays.
          ls_capacitywd1-createdby        = sy-uname.
          GET TIME STAMP FIELD ls_capacitywd1-createdat.

*======================================================
*          SAVE CAPACITY WORKING DAYS
*======================================================
          MODIFY zdt_capacitywd FROM @ls_capacitywd1.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to Capacity Working Days Table').
            RETURN.
          ENDIF.

          COMMIT WORK.
          response->set_status( i_code = 200 ).
          response->set_text( 'Data saved successfully to Capacity Working Days Table').

*======================================================
*           EXPLODE BOM
*======================================================
        ELSEIF lv_type = 'EXPLODEBOM'.
          explode_bom( io_response = response
                       iv_material = VALUE #( lt_req[ name = 'material' ]-value OPTIONAL )
                       iv_plant    = VALUE #( lt_req[ name = 'plant' ]-value OPTIONAL )
                       iv_date     = VALUE #( lt_req[ name = 'date' ]-value OPTIONAL )
                       iv_quantity = VALUE #( lt_req[ name = 'quantity' ]-value OPTIONAL ) ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_error).
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).
    ENDTRY.
  ENDMETHOD.


  METHOD explode_bom.

* ---------- Variable declarations ----------
    DATA: ls_out    TYPE ty_out,                           " Final output sent back
          ls_api    TYPE ty_api_resp,                      " Response from BOM API
          ls_item   TYPE ty_bom_item,                      " One BOM item from API
          ls_comp   TYPE ty_out_item,                      " One component for output
          lt_link   TYPE STANDARD TABLE OF i_materialbomlink,  " BOM link table
          ls_link   TYPE i_materialbomlink,                " One BOM link row
          lv_bom    TYPE string,                           " BOM number
          lv_var    TYPE string,                           " BOM variant
          lv_matnr  TYPE string,                           " Material
          lv_plant  TYPE string,                           " Plant
          lv_date   TYPE string,                           " Explosion date
          lv_qty_dec TYPE p LENGTH 15 DECIMALS 3,          " Required quantity (numeric)
          lv_item_qty TYPE p LENGTH 15 DECIMALS 3,         " BOM item qty per unit
          lv_base_dec TYPE p LENGTH 15 DECIMALS 3,         " BOM header base qty
          lv_result   TYPE p LENGTH 15 DECIMALS 3,         " Component qty for required qty
          lv_qty    TYPE string,                           " Required quantity (API format)
          lv_url    TYPE string,                           " API URL
          lv_code   TYPE i,                                " HTTP status code
          lv_json   TYPE string,                           " API response text
          lv_error  TYPE string,                           " Error text
          lo_dest   TYPE REF TO if_http_destination,      " HTTP destination
          lo_client TYPE REF TO if_web_http_client,       " HTTP client
          lo_req    TYPE REF TO if_web_http_request,      " HTTP request
          lo_resp   TYPE REF TO if_web_http_response,     " HTTP response
          lx_err    TYPE REF TO cx_root.                  " Exception object

* ---------- Set response type as JSON ----------
    io_response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).

* ---------- Clean the input values ----------
    lv_matnr = to_upper( condense( iv_material ) ).   " Material in upper case
    lv_plant = condense( iv_plant ).                  " Remove extra spaces
    lv_date  = condense( iv_date ).                   " Date format YYYY-MM-DD

* ---------- Required quantity = Sales Plan quantity (default 1 if missing/invalid) ----------
    lv_qty_dec = 1.
    IF iv_quantity IS NOT INITIAL.
      TRY.
          lv_qty_dec = condense( iv_quantity ).
        CATCH cx_sy_conversion_error.
          lv_qty_dec = 1.
      ENDTRY.
    ENDIF.
    IF lv_qty_dec <= 0.
      lv_qty_dec = 1.
    ENDIF.
    lv_qty = |{ lv_qty_dec NUMBER = RAW DECIMALS = 3 }|.

* ---------- Check mandatory inputs ----------
    IF lv_matnr IS INITIAL OR lv_plant IS INITIAL.
      io_response->set_status( i_code = 400 ).
      io_response->set_text( `{"error":"material / plant missing"}` ).
      RETURN.
    ENDIF.

* ---------- Use today's date if date is not given ----------
    IF lv_date IS INITIAL.
      lv_date = |{ cl_abap_context_info=>get_system_date( ) DATE = ISO }|.
    ENDIF.

* ---------- Get BOM number and variant for the material ----------
    SELECT FROM i_materialbomlink
      FIELDS billofmaterial, billofmaterialvariant
      WHERE material                   = @lv_matnr
        AND plant                      = @lv_plant
        AND billofmaterialcategory     = 'M'
        AND billofmaterialvariantusage = '1'
      ORDER BY billofmaterialvariant
      INTO CORRESPONDING FIELDS OF TABLE @lt_link
      UP TO 1 ROWS.

* ---------- Stop if no BOM is found ----------
    READ TABLE lt_link INTO ls_link INDEX 1.
    IF sy-subrc <> 0.
      io_response->set_status( i_code = 404 ).
      io_response->set_text( `{"error":"BOM not found"}` ).
      RETURN.
    ENDIF.

    lv_bom = ls_link-billofmaterial.          " BOM number
    lv_var = ls_link-billofmaterialvariant.   " BOM variant

* ---------- Build the API URL step by step ----------
    lv_url = `https://my440326-api.s4hana.cloud.sap/sap/opu/odata/sap/API_BILL_OF_MATERIAL_SRV;v=0002/ExplodeBOM`.
    lv_url = lv_url && `?BillOfMaterial=%27` && lv_bom && `%27`.
    lv_url = lv_url && `&BillOfMaterialCategory=%27M%27`.
    lv_url = lv_url && `&BillOfMaterialVariant=%27` && lv_var && `%27`.
    lv_url = lv_url && `&BillOfMaterialVersion=%27%27`.
    lv_url = lv_url && `&EngineeringChangeDocument=%27%27`.
    lv_url = lv_url && `&Material=%27` && cl_web_http_utility=>escape_url( lv_matnr ) && `%27`.
    lv_url = lv_url && `&Plant=%27` && lv_plant && `%27`.
    lv_url = lv_url && `&BillOfMaterialItemCategory=%27%27`.
    lv_url = lv_url && `&BOMExplosionApplication=%27PP01%27`.
    lv_url = lv_url && `&BOMExplosionAssembly=%27%27`.
    lv_url = lv_url && `&BOMExplosionDate=datetime%27` && lv_date && `T00%3A00%3A00%27`.
    lv_url = lv_url && `&BOMExplosionIsLimited=false`.
    lv_url = lv_url && `&BOMExplosionIsMultilevel=true`.
    lv_url = lv_url && `&BOMExplosionLevel=20.000m`.
    lv_url = lv_url && `&BOMItmQtyIsScrapRelevant=%27%27`.
    lv_url = lv_url && `&MaterialProvisionFltrType=%27%20%27`.
    lv_url = lv_url && `&RequiredQuantity=` && lv_qty && `m`.
    lv_url = lv_url && `&SparePartFltrType=%27%20%27`.

* ---------- Call the BOM API ----------
    TRY.
        lo_dest   = cl_http_destination_provider=>create_by_url( i_url = lv_url ).
        lo_client = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).
        lo_req    = lo_client->get_http_request( ).

        " TODO: use communication arrangement instead of hardcoded credentials
        lo_req->set_authorization_basic( i_username = `YASH_DEV`
                                         i_password = `QcoHQzH(fu7V%>y7pkrUoL[$tcc>Sd%xJEF2F<iW` ).
        lo_req->set_header_field( i_name = 'Accept' i_value = 'application/json' ).

        lo_resp = lo_client->execute( if_web_http_client=>get ).   " Send GET request
        lv_code = lo_resp->get_status( )-code.                     " Read status code
        lv_json = lo_resp->get_text( ).                            " Read response text
        lo_client->close( ).

      CATCH cx_http_dest_provider_error cx_web_http_client_error INTO lx_err.
        " API call failed, send error back
        io_response->set_status( i_code = 500 ).
        ls_out-error = lx_err->get_text( ).
        io_response->set_text( /ui2/cl_json=>serialize( data = ls_out pretty_name = /ui2/cl_json=>pretty_mode-low_case ) ).
        RETURN.
    ENDTRY.

* ---------- Check API status ----------
    IF lv_code <> 200.
      io_response->set_status( i_code = 500 ).
      lv_error = |BOM API Error { lv_code }|.
      ls_out-error = lv_error.
      io_response->set_text( /ui2/cl_json=>serialize( data = ls_out pretty_name = /ui2/cl_json=>pretty_mode-low_case ) ).
      RETURN.
    ENDIF.

* ---------- Convert API JSON into ABAP structure ----------
    /ui2/cl_json=>deserialize( EXPORTING json = lv_json CHANGING data = ls_api ).

* ---------- Copy component and quantity to output table ----------
    LOOP AT ls_api-d-results INTO ls_item.
      ls_comp-component = ls_item-bill_of_material_component.        " Component
      CLEAR: lv_item_qty, lv_base_dec.
      TRY.
          lv_item_qty = condense( ls_item-bill_of_material_item_quantity ).
          lv_base_dec = condense( ls_item-b_o_m_header_quantity_primary ).
        CATCH cx_sy_conversion_error.
          lv_item_qty = 0.
      ENDTRY.
      IF lv_base_dec <= 0.
        lv_base_dec = 1.
      ENDIF.
      " Ratio (component : base) x required quantity
      lv_result = lv_item_qty * lv_qty_dec / lv_base_dec.
      ls_comp-base     = lv_qty.                                        " base = required qty
      ls_comp-quantity = |{ lv_result NUMBER = RAW DECIMALS = 3 }|.
      APPEND ls_comp TO ls_out-value.
    ENDLOOP.

* ---------- Send final JSON response ----------
    io_response->set_text( /ui2/cl_json=>serialize( data = ls_out pretty_name = /ui2/cl_json=>pretty_mode-low_case ) ).

  ENDMETHOD.
ENDCLASS.
