*" OLD Gate In and Updated Subcon Class """
*CLASS zcl_gateentry_inward DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    "====================================================================
*    " Type: ty_gate_entry_item
*    " Purpose: Represents a single PO/Item line in the Gate Entry
*    " Source: aItems[] pushed in the ITEM DATA + BALANCE VALIDATION block
*    "====================================================================
*    TYPES: BEGIN OF ty_gate_entry_item,
*             ponumber          TYPE string,
*             gateentrynumber   TYPE string,
*             potype            TYPE string,
*             item              TYPE string,
*             material          TYPE string,
*             description       TYPE string,
*             poquantity        TYPE string,
*             scheduledquantity TYPE string,
*             invoicequantity   TYPE string,
*             receivedquantity  TYPE string,
*             balancequantity   TYPE string,
*             quantityunit      TYPE string,
*             unitprice         TYPE string,
*             total             TYPE string,
*           END OF ty_gate_entry_item.
*
*    "====================================================================
*    " Type: ty_gate_entry_items
*    " Purpose: Internal table containing multiple Gate Entry item lines
*    " Key: Non-unique composite key on PONumber, GateEntryNumber, Item
*    "====================================================================
*    TYPES ty_gate_entry_items TYPE TABLE OF ty_gate_entry_item
*      WITH NON-UNIQUE KEY ponumber gateentrynumber item.
*
*    "====================================================================
*    " Type: ty_subcon_component
*    " Purpose: Represents a single subcontracting component line
*    " Source: aComponents[] pushed in the COMPONENT DATA block
*    "====================================================================
*    TYPES: BEGIN OF ty_subcon_component,
*             gateentrynumber   TYPE string,
*             componentcode     TYPE string,
*             componentname     TYPE string,
*             componentquantity TYPE string,
*             unitofmeasure     TYPE string,
*           END OF ty_subcon_component.
*
*    "====================================================================
*    " Type: ty_subcon_components
*    " Purpose: Internal table containing multiple subcon component lines
*    " Key: Non-unique composite key on GateEntryNumber, ComponentCode
*    "====================================================================
*    TYPES ty_subcon_components TYPE TABLE OF ty_subcon_component
*      WITH NON-UNIQUE KEY gateentrynumber componentcode.
*
*
*    "====================================================================
*    " Type: ty_gate_entry
*    " Purpose: Structure to represent the complete Gate Entry header + details
*    " This mirrors the JSON payload (oPayload) sent via $.ajax POST
*    " Fields:
*    "   - Header fields:              from oHeader in onSave()
*    "   - to_ItemData:                Navigation property to item lines
*    "   - to_SubconComponentData:     Navigation property to component lines
*    "====================================================================
*    TYPES: BEGIN OF ty_gate_entry,
*             asnnumber                TYPE string,
*             purchaseorder            TYPE string,
*             gateentrynumber          TYPE string,
*             plant                    TYPE string,
*             dcnumber                 TYPE string,
*             suppliername             TYPE string,
*             gatenumber               TYPE string,
*             shift                    TYPE string,
*             gateentrydate            TYPE string,
*             gateentrytime            TYPE string,
*             gateperson               TYPE string,
*             challandate              TYPE string,
*             pucvalidity              TYPE string,
*             drivername               TYPE string,
*             drivermobilenumber       TYPE string,
*             transportername          TYPE string,
*             transporterinvoicenumber TYPE string,
*             supplierinvoicenumber    TYPE string,
*             supplierinvoicedate      TYPE string,
*             vehicletype              TYPE string,
*             ewaybillnumber           TYPE string,
*             ewaybilldate             TYPE string,
*             einvoicenumber           TYPE string,
*             einvoicedate             TYPE string,
*             fromdestination          TYPE string,
*             vehiclenumber            TYPE string,
*             modeoftransport          TYPE string,
*             to_itemdata              TYPE ty_gate_entry_items,
*             to_subconcomponentdata   TYPE ty_subcon_components,
*           END OF ty_gate_entry.
*    INTERFACES if_http_service_extension .
*    INTERFACES if_oo_adt_classrun.
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS ZCL_GATEENTRY_INWARD IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*    TRY.
*        DATA: ls_gateentry_data TYPE ty_gate_entry.
*
*        " Getting the Fields sent at the URL
*        DATA(lt_request) = request->get_form_fields( ).
*
*        " Getting the Payload sent at the POST call
*        DATA(lv_req_payload) = request->get_text( ).
*
*        xco_cp_json=>data->from_string( lv_req_payload )->write_to( REF #( ls_gateentry_data ) ).
*
*        response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
*        response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*
*        DATA: ls_header     TYPE zdt_gateentry_in,
*              lt_items      TYPE TABLE OF zdt_gtentry_item,
*              lt_components TYPE TABLE OF zdt_gtntry_cmpnt,
*              ls_item       TYPE zdt_gtentry_item,
*              ls_component  TYPE zdt_gtntry_cmpnt.
*        DATA: lv_timestamp TYPE timestampl.
*        GET TIME STAMP FIELD lv_timestamp.
**        DATA(lv_timestamp) = cl_abap_context_info=>get_system_time( ).
*        DATA(lv_user)       = cl_abap_context_info=>get_user_technical_name( ).
*
*        " ---------- Map Header ----------
*        ls_header-client                    = sy-mandt.
*        ls_header-gateentrynumber           = ls_gateentry_data-gateentrynumber.
*        ls_header-purchaseorder             = ls_gateentry_data-purchaseorder.
*        ls_header-dcnumber                  = ls_gateentry_data-dcnumber.
*        ls_header-plant                     = ls_gateentry_data-plant.
*        ls_header-suppliername              = ls_gateentry_data-suppliername.
*        ls_header-gatenumber                = ls_gateentry_data-gatenumber.
*        ls_header-shift                     = ls_gateentry_data-shift.
*        ls_header-gateentrydate             = ls_gateentry_data-gateentrydate.
*        ls_header-gateentrytime             = ls_gateentry_data-gateentrytime.
*        ls_header-gateperson                = ls_gateentry_data-gateperson.
*        ls_header-challandate               = ls_gateentry_data-challandate.
*        ls_header-pucvalidity               = ls_gateentry_data-pucvalidity.
*        ls_header-drivername                = ls_gateentry_data-drivername.
*        ls_header-transportername           = ls_gateentry_data-transportername.
*        ls_header-supplierinvoicenumber     = ls_gateentry_data-supplierinvoicenumber.
*        ls_header-supplierinvoicedate       = ls_gateentry_data-supplierinvoicedate.
*        ls_header-transporterinvoicenumber  = ls_gateentry_data-transporterinvoicenumber.
*        ls_header-drivermobilenumber        = ls_gateentry_data-drivermobilenumber.
*        ls_header-vehicletype               = ls_gateentry_data-vehicletype.
*        ls_header-ewaybillnumber            = ls_gateentry_data-ewaybillnumber.
*        ls_header-ewaybilldate              = ls_gateentry_data-ewaybilldate.
*        ls_header-einvoicenumber            = ls_gateentry_data-einvoicenumber.
*        ls_header-einvoicedate              = ls_gateentry_data-einvoicedate.
*        ls_header-modeoftransport           = ls_gateentry_data-modeoftransport.
*        ls_header-fromdestination           = ls_gateentry_data-fromdestination.
*        ls_header-vehiclenumber             = ls_gateentry_data-vehiclenumber.
*        ls_header-createdby                 = lv_user.
*        ls_header-createdat                 = lv_timestamp.
*        ls_header-lastchangedby             = lv_user.
*        ls_header-lastchangedat             = lv_timestamp.
*        ls_header-locallastchangedat        = lv_timestamp.
*
*        " ---------- Map Items ----------
*        LOOP AT ls_gateentry_data-to_itemdata INTO DATA(ls_src_item).
*          CLEAR ls_item.
*          ls_item-client               = sy-mandt.
*          ls_item-gateentrynumber      = ls_src_item-gateentrynumber.
*          ls_item-poitem               = ls_src_item-item.
*          ls_item-purchaseorder        = ls_src_item-ponumber.
*          ls_item-purchaseordertype    = ls_src_item-potype.
*          ls_item-material             = ls_src_item-material.
*          ls_item-materialdescription  = ls_src_item-description.
*          ls_item-quantityunit         = ls_src_item-quantityunit.
*          ls_item-poquantity           = ls_src_item-poquantity.
*          ls_item-scheduledquantity    = ls_src_item-scheduledquantity.
*          ls_item-invoicequantity      = ls_src_item-invoicequantity.
*          ls_item-balancequantity      = ls_src_item-balancequantity.
*          ls_item-receivedquantity     = ls_src_item-receivedquantity.
*          ls_item-unitprice            = ls_src_item-unitprice.
*          ls_item-total                = ls_src_item-total.
*          ls_item-createdby            = lv_user.
*          ls_item-createdat            = lv_timestamp.
*          ls_item-lastchangedby        = lv_user.
*          ls_item-lastchangedat        = lv_timestamp.
*          ls_item-locallastchangedat   = lv_timestamp.
*
*          APPEND ls_item TO lt_items.
*        ENDLOOP.
*
*        " ---------- Map Components ----------
*        LOOP AT ls_gateentry_data-to_subconcomponentdata INTO DATA(ls_src_comp).
*          CLEAR ls_component.
*          ls_component-client               = sy-mandt.
*          ls_component-indexno              = sy-tabix.
*          ls_component-gateentrynumber      = ls_src_comp-gateentrynumber.
*          ls_component-componentcode        = ls_src_comp-componentcode.
*          ls_component-componentname        = ls_src_comp-componentname.
*          ls_component-componentquantity    = ls_src_comp-componentquantity.
*          ls_component-unitofmeasure        = ls_src_comp-unitofmeasure.
*          ls_component-createdby            = lv_user.
*          ls_component-createdat            = lv_timestamp.
*          ls_component-lastchangedby        = lv_user.
*          ls_component-lastchangedat        = lv_timestamp.
*          ls_component-locallastchangedat   = lv_timestamp.
*
*          APPEND ls_component TO lt_components.
*        ENDLOOP.
*
*        " ---------- Persist to Database ----------
*        TRY.
*            INSERT zdt_gateentry_in FROM @ls_header.
*
*            IF lt_items IS NOT INITIAL.
*              INSERT zdt_gtentry_item FROM TABLE @lt_items.
*            ENDIF.
*
*            IF lt_components IS NOT INITIAL.
*              INSERT zdt_gtntry_cmpnt FROM TABLE @lt_components.
*            ENDIF.
*
*            COMMIT WORK AND WAIT.
*
*            response->set_status( i_code = 201 ).
*            response->set_text( |Gate Entry { ls_header-gateentrynumber } saved successfully| ).
*
*          CATCH cx_root INTO DATA(lx_db_error).
*            ROLLBACK WORK.
*            response->set_status( i_code = 500 ).
*            response->set_text( |Database error: { lx_db_error->get_text( ) }| ).
*        ENDTRY.
*
*      CATCH cx_root INTO DATA(lx_error).
*        response->set_status( i_code = 500 ).
*        response->set_text( |Error: { lx_error->get_text( ) }| ).
*    ENDTRY.
*  ENDMETHOD.
*
*
*  METHOD if_oo_adt_classrun~main.
*    UPDATE zdt_gtentry_item
*        SET receivedquantity = '10',
*            balancequantity  = '58'
*        WHERE gateentrynumber = 'P1001/INW/26-27/8'
*          AND purchaseorder   = '1030000003'
*          AND poitem           = '10'
*          AND material         = 'SUBCON_MAIN'.
*
*
*  ENDMETHOD.
*ENDCLASS.

*CLASS zcl_gateentry_inward DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*
*    "====================================================================
*    " Type: ty_gate_entry_item
*    " Purpose: Represents a single PO/Item line in the Gate Entry
*    " Source: aItems[] pushed in the ITEM DATA + BALANCE VALIDATION block
*    "====================================================================
*    TYPES: BEGIN OF ty_gate_entry_item,
*             ponumber          TYPE string,
*             gateentrynumber   TYPE string,
*             potype            TYPE string,
*             item              TYPE string,
*             material          TYPE string,
*             description       TYPE string,
*             poquantity        TYPE string,
*             scheduledquantity TYPE string,
*             invoicequantity   TYPE string,
*             receivedquantity  TYPE string,
*             balancequantity   TYPE string,
*             quantityunit      TYPE string,
*             unitprice         TYPE string,
*             total             TYPE string,
*           END OF ty_gate_entry_item.
*
*    "====================================================================
*    " Type: ty_gate_entry_items
*    " Purpose: Internal table containing multiple Gate Entry item lines
*    " Key: Non-unique composite key on PONumber, GateEntryNumber, Item
*    "====================================================================
*    TYPES ty_gate_entry_items TYPE TABLE OF ty_gate_entry_item
*      WITH NON-UNIQUE KEY ponumber gateentrynumber item.
*
*    "====================================================================
*    " Type: ty_subcon_component
*    " Purpose: Represents a single subcontracting component line
*    " Source: aComponents[] pushed in the COMPONENT DATA block
*    "====================================================================
*    TYPES: BEGIN OF ty_subcon_component,
*             gateentrynumber   TYPE string,
*             ponumber          TYPE string,   " multi-PO: link component to PO line
*             item              TYPE string,   " multi-PO: link component to PO item
*             componentcode     TYPE string,
*             componentname     TYPE string,
*             componentquantity TYPE string,
*             unitofmeasure     TYPE string,
*           END OF ty_subcon_component.
*
*    "====================================================================
*    " Type: ty_subcon_components
*    " Purpose: Internal table containing multiple subcon component lines
*    " Key: Non-unique composite key on GateEntryNumber, ComponentCode
*    "====================================================================
*    TYPES ty_subcon_components TYPE TABLE OF ty_subcon_component
*      WITH NON-UNIQUE KEY gateentrynumber componentcode.
*
*
*    "====================================================================
*    " Type: ty_gate_entry
*    " Purpose: Structure to represent the complete Gate Entry header + details
*    " This mirrors the JSON payload (oPayload) sent via $.ajax POST
*    " Fields:
*    "   - Header fields:              from oHeader in onSave()
*    "   - to_ItemData:                Navigation property to item lines
*    "   - to_SubconComponentData:     Navigation property to component lines
*    "====================================================================
*    TYPES: BEGIN OF ty_gate_entry,
*             asnnumber                TYPE string,
*             purchaseorder            TYPE string,
*             gateentrynumber          TYPE string,
*             plant                    TYPE string,
*             dcnumber                 TYPE string,
*             suppliername             TYPE string,
*             gatenumber               TYPE string,
*             shift                    TYPE string,
*             gateentrydate            TYPE string,
*             gateentrytime            TYPE string,
*             gateperson               TYPE string,
*             challandate              TYPE string,
*             pucvalidity              TYPE string,
*             drivername               TYPE string,
*             drivermobilenumber       TYPE string,
*             transportername          TYPE string,
*             transporterinvoicenumber TYPE string,
*             supplierinvoicenumber    TYPE string,
*             supplierinvoicedate      TYPE string,
*             vehicletype              TYPE string,
*             ewaybillnumber           TYPE string,
*             ewaybilldate             TYPE string,
*             einvoicenumber           TYPE string,
*             einvoicedate             TYPE string,
*             fromdestination          TYPE string,
*             vehiclenumber            TYPE string,
*             modeoftransport          TYPE string,
*             to_itemdata              TYPE ty_gate_entry_items,
*             to_subconcomponentdata   TYPE ty_subcon_components,
*           END OF ty_gate_entry.
*    INTERFACES if_http_service_extension .
*    INTERFACES if_oo_adt_classrun.
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*ENDCLASS.
*
*
*
*CLASS ZCL_GATEENTRY_INWARD IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*    TRY.
*        DATA: ls_gateentry_data TYPE ty_gate_entry.
*
*        " Getting the Fields sent at the URL
*        DATA(lt_request) = request->get_form_fields( ).
*
*        " Getting the Payload sent at the POST call
*        DATA(lv_req_payload) = request->get_text( ).
*
*        xco_cp_json=>data->from_string( lv_req_payload )->write_to( REF #( ls_gateentry_data ) ).
*
*        response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
*        response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*
*        DATA: ls_header     TYPE zdt_gateentry_in,
*              lt_items      TYPE TABLE OF zdt_gtentry_item,
*              lt_components TYPE TABLE OF zdt_gtntry_cmpnt,
*              ls_item       TYPE zdt_gtentry_item,
*              ls_component  TYPE zdt_gtntry_cmpnt.
*        DATA: lv_timestamp TYPE timestampl.
*        GET TIME STAMP FIELD lv_timestamp.
**        DATA(lv_timestamp) = cl_abap_context_info=>get_system_time( ).
*        DATA(lv_user)       = cl_abap_context_info=>get_user_technical_name( ).
*
*        " ---------- Map Header ----------
*        ls_header-client                    = sy-mandt.
*        ls_header-gateentrynumber           = ls_gateentry_data-gateentrynumber.
*        ls_header-purchaseorder             = ls_gateentry_data-purchaseorder.
*        ls_header-dcnumber                  = ls_gateentry_data-dcnumber.
*        ls_header-plant                     = ls_gateentry_data-plant.
*        ls_header-suppliername              = ls_gateentry_data-suppliername.
*        ls_header-gatenumber                = ls_gateentry_data-gatenumber.
*        ls_header-shift                     = ls_gateentry_data-shift.
*        ls_header-gateentrydate             = ls_gateentry_data-gateentrydate.
*        ls_header-gateentrytime             = ls_gateentry_data-gateentrytime.
*        ls_header-gateperson                = ls_gateentry_data-gateperson.
*        ls_header-challandate               = ls_gateentry_data-challandate.
*        ls_header-pucvalidity               = ls_gateentry_data-pucvalidity.
*        ls_header-drivername                = ls_gateentry_data-drivername.
*        ls_header-transportername           = ls_gateentry_data-transportername.
*        ls_header-supplierinvoicenumber     = ls_gateentry_data-supplierinvoicenumber.
*        ls_header-supplierinvoicedate       = ls_gateentry_data-supplierinvoicedate.
*        ls_header-transporterinvoicenumber  = ls_gateentry_data-transporterinvoicenumber.
*        ls_header-drivermobilenumber        = ls_gateentry_data-drivermobilenumber.
*        ls_header-vehicletype               = ls_gateentry_data-vehicletype.
*        ls_header-ewaybillnumber            = ls_gateentry_data-ewaybillnumber.
*        ls_header-ewaybilldate              = ls_gateentry_data-ewaybilldate.
*        ls_header-einvoicenumber            = ls_gateentry_data-einvoicenumber.
*        ls_header-einvoicedate              = ls_gateentry_data-einvoicedate.
*        ls_header-modeoftransport           = ls_gateentry_data-modeoftransport.
*        ls_header-fromdestination           = ls_gateentry_data-fromdestination.
*        ls_header-vehiclenumber             = ls_gateentry_data-vehiclenumber.
*        ls_header-createdby                 = lv_user.
*        ls_header-createdat                 = lv_timestamp.
*        ls_header-lastchangedby             = lv_user.
*        ls_header-lastchangedat             = lv_timestamp.
*        ls_header-locallastchangedat        = lv_timestamp.
*
*        " ---------- Map Items ----------
*        LOOP AT ls_gateentry_data-to_itemdata INTO DATA(ls_src_item).
*          CLEAR ls_item.
*          ls_item-client               = sy-mandt.
*          ls_item-gateentrynumber      = ls_src_item-gateentrynumber.
*          " PO + Item are part of the table key -> normalise leading zeros
*          IF ls_src_item-ponumber IS NOT INITIAL.     " Without PO lines keep a blank PO
*            ls_item-purchaseorder      = |{ condense( ls_src_item-ponumber ) ALPHA = IN WIDTH = 10 }|.
*          ENDIF.
*          ls_item-poitem               = condense( ls_src_item-item ).
*          ls_item-purchaseordertype    = ls_src_item-potype.
*          ls_item-material             = ls_src_item-material.
*          ls_item-materialdescription  = ls_src_item-description.
*          ls_item-quantityunit         = ls_src_item-quantityunit.
*          ls_item-poquantity           = ls_src_item-poquantity.
*          ls_item-scheduledquantity    = ls_src_item-scheduledquantity.
*          ls_item-invoicequantity      = ls_src_item-invoicequantity.
*          ls_item-balancequantity      = ls_src_item-balancequantity.
*          ls_item-receivedquantity     = ls_src_item-receivedquantity.
*          ls_item-unitprice            = ls_src_item-unitprice.
*          ls_item-total                = ls_src_item-total.
*          ls_item-createdby            = lv_user.
*          ls_item-createdat            = lv_timestamp.
*          ls_item-lastchangedby        = lv_user.
*          ls_item-lastchangedat        = lv_timestamp.
*          ls_item-locallastchangedat   = lv_timestamp.
*
*          " Same PO + Item twice in one Gate Entry is not allowed (DB key)
*          IF line_exists( lt_items[ purchaseorder = ls_item-purchaseorder
*                                    poitem        = ls_item-poitem ] ).
*            response->set_status( i_code = 400 ).
*            response->set_text( |PO { ls_item-purchaseorder } / Item { ls_item-poitem } is selected more than once. Select it only once.| ).
*            RETURN.
*          ENDIF.
*
*          APPEND ls_item TO lt_items.
*        ENDLOOP.
*
*        " ---------- Map Components ----------
*        LOOP AT ls_gateentry_data-to_subconcomponentdata INTO DATA(ls_src_comp).
*          CLEAR ls_component.
*          ls_component-client               = sy-mandt.
*          ls_component-indexno              = sy-tabix.
*          ls_component-gateentrynumber      = ls_src_comp-gateentrynumber.
*          ls_component-componentcode        = ls_src_comp-componentcode.
*          IF ls_src_comp-ponumber IS NOT INITIAL.
*            ls_component-purchaseorder      = |{ condense( ls_src_comp-ponumber ) ALPHA = IN WIDTH = 10 }|.
*          ENDIF.
*          ls_component-poitem               = condense( ls_src_comp-item ).
*          ls_component-componentname        = ls_src_comp-componentname.
*          ls_component-componentquantity    = ls_src_comp-componentquantity.
*          ls_component-unitofmeasure        = ls_src_comp-unitofmeasure.
*          ls_component-createdby            = lv_user.
*          ls_component-createdat            = lv_timestamp.
*          ls_component-lastchangedby        = lv_user.
*          ls_component-lastchangedat        = lv_timestamp.
*          ls_component-locallastchangedat   = lv_timestamp.
*
*          APPEND ls_component TO lt_components.
*        ENDLOOP.
*
*        " ---------- Persist to Database ----------
*        TRY.
*            INSERT zdt_gateentry_in FROM @ls_header.
*
*            IF lt_items IS NOT INITIAL.
*              INSERT zdt_gtentry_item FROM TABLE @lt_items.
*            ENDIF.
*
*            IF lt_components IS NOT INITIAL.
*              INSERT zdt_gtntry_cmpnt FROM TABLE @lt_components.
*            ENDIF.
*
*            COMMIT WORK AND WAIT.
*
*            response->set_status( i_code = 201 ).
*            response->set_text( |Gate Entry { ls_header-gateentrynumber } saved successfully| ).
*
*          CATCH cx_sy_open_sql_db INTO DATA(lx_dup).
*            ROLLBACK WORK.
*            response->set_status( i_code = 500 ).
*            response->set_text( |Gate Entry { ls_header-gateentrynumber } could not be saved (duplicate entry). | &&
*                                |Please refresh and post again. ({ lx_dup->get_text( ) })| ).
*
*          CATCH cx_root INTO DATA(lx_db_error).
*            ROLLBACK WORK.
*            response->set_status( i_code = 500 ).
*            response->set_text( |Database error: { lx_db_error->get_text( ) }| ).
*        ENDTRY.
*
*      CATCH cx_root INTO DATA(lx_error).
*        response->set_status( i_code = 500 ).
*        response->set_text( |Error: { lx_error->get_text( ) }| ).
*    ENDTRY.
*  ENDMETHOD.
*
*
*  METHOD if_oo_adt_classrun~main.
*    UPDATE zdt_gtentry_item
*        SET receivedquantity = '10',
*            balancequantity  = '58'
*        WHERE gateentrynumber = 'P1001/INW/26-27/8'
*          AND purchaseorder   = '1030000003'
*          AND poitem           = '10'
*          AND material         = 'SUBCON_MAIN'.
*
*
*  ENDMETHOD.
*ENDCLASS.

CLASS zcl_gateentry_inward DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    "====================================================================
    " Type: ty_gate_entry_item
    " Purpose: Represents a single PO/Item line in the Gate Entry
    " Source: aItems[] pushed in the ITEM DATA + BALANCE VALIDATION block
    "====================================================================
    TYPES: BEGIN OF ty_gate_entry_item,
             ponumber          TYPE string,
             gateentrynumber   TYPE string,
             potype            TYPE string,
             item              TYPE string,
             scheduleline      TYPE string,   " PO schedule line (delivery date)
             material          TYPE string,
             description       TYPE string,
             poquantity        TYPE string,
             scheduledquantity TYPE string,
             invoicequantity   TYPE string,
             receivedquantity  TYPE string,
             balancequantity   TYPE string,
             quantityunit      TYPE string,
             unitprice         TYPE string,
             total             TYPE string,
           END OF ty_gate_entry_item.

    "====================================================================
    " Type: ty_gate_entry_items
    " Purpose: Internal table containing multiple Gate Entry item lines
    " Key: Non-unique composite key on PONumber, GateEntryNumber, Item
    "====================================================================
    TYPES ty_gate_entry_items TYPE TABLE OF ty_gate_entry_item
      WITH NON-UNIQUE KEY ponumber gateentrynumber item.

    "====================================================================
    " Type: ty_subcon_component
    " Purpose: Represents a single subcontracting component line
    " Source: aComponents[] pushed in the COMPONENT DATA block
    "====================================================================
    TYPES: BEGIN OF ty_subcon_component,
             gateentrynumber   TYPE string,
             ponumber          TYPE string,   " multi-PO: link component to PO line
             item              TYPE string,   " multi-PO: link component to PO item
             componentcode     TYPE string,
             componentname     TYPE string,
             componentquantity TYPE string,
             unitofmeasure     TYPE string,
           END OF ty_subcon_component.

    "====================================================================
    " Type: ty_subcon_components
    " Purpose: Internal table containing multiple subcon component lines
    " Key: Non-unique composite key on GateEntryNumber, ComponentCode
    "====================================================================
    TYPES ty_subcon_components TYPE TABLE OF ty_subcon_component
      WITH NON-UNIQUE KEY gateentrynumber componentcode.


    "====================================================================
    " Type: ty_gate_entry
    " Purpose: Structure to represent the complete Gate Entry header + details
    " This mirrors the JSON payload (oPayload) sent via $.ajax POST
    " Fields:
    "   - Header fields:              from oHeader in onSave()
    "   - to_ItemData:                Navigation property to item lines
    "   - to_SubconComponentData:     Navigation property to component lines
    "====================================================================
    TYPES: BEGIN OF ty_gate_entry,
             asnnumber                TYPE string,
             purchaseorder            TYPE string,
             gateentrynumber          TYPE string,
             plant                    TYPE string,
             dcnumber                 TYPE string,
             suppliername             TYPE string,
             gatenumber               TYPE string,
             shift                    TYPE string,
             gateentrydate            TYPE string,
             gateentrytime            TYPE string,
             gateperson               TYPE string,
             challandate              TYPE string,
             pucvalidity              TYPE string,
             drivername               TYPE string,
             drivermobilenumber       TYPE string,
             transportername          TYPE string,
             transporterinvoicenumber TYPE string,
             supplierinvoicenumber    TYPE string,
             deliverynote             Type string,
             supplierinvoicedate      TYPE string,
             vehicletype              TYPE string,
             ewaybillnumber           TYPE string,
             ewaybilldate             TYPE string,
             einvoicenumber           TYPE string,
             einvoicedate             TYPE string,
             fromdestination          TYPE string,
             vehiclenumber            TYPE string,
             modeoftransport          TYPE string,
             to_itemdata              TYPE ty_gate_entry_items,
             to_subconcomponentdata   TYPE ty_subcon_components,
           END OF ty_gate_entry.
    INTERFACES if_http_service_extension .
    INTERFACES if_oo_adt_classrun.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_GATEENTRY_INWARD IMPLEMENTATION.
  METHOD if_http_service_extension~handle_request.
    TRY.
        DATA: ls_gateentry_data TYPE ty_gate_entry.

        " Getting the Fields sent at the URL
        DATA(lt_request) = request->get_form_fields( ).

        " Getting the Payload sent at the POST call
        DATA(lv_req_payload) = request->get_text( ).

        xco_cp_json=>data->from_string( lv_req_payload )->write_to( REF #( ls_gateentry_data ) ).

        response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
        response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

        DATA: ls_header     TYPE zdt_gateentry_in,
              lt_items      TYPE TABLE OF zdt_gtentry_item,
              lt_components TYPE TABLE OF zdt_gtntry_cmpnt,
              ls_item       TYPE zdt_gtentry_item,
              ls_component  TYPE zdt_gtntry_cmpnt.
        DATA: lv_timestamp TYPE timestampl.
        GET TIME STAMP FIELD lv_timestamp.
*        DATA(lv_timestamp) = cl_abap_context_info=>get_system_time( ).
        DATA(lv_user)       = cl_abap_context_info=>get_user_technical_name( ).

        " ---------- Map Header ----------
        ls_header-client                    = sy-mandt.
        ls_header-gateentrynumber           = ls_gateentry_data-gateentrynumber.
        ls_header-purchaseorder             = ls_gateentry_data-purchaseorder.
        ls_header-dcnumber                  = ls_gateentry_data-dcnumber.
        ls_header-plant                     = ls_gateentry_data-plant.
        ls_header-suppliername              = ls_gateentry_data-suppliername.
        ls_header-gatenumber                = ls_gateentry_data-gatenumber.
        ls_header-shift                     = ls_gateentry_data-shift.
        ls_header-gateentrydate             = ls_gateentry_data-gateentrydate.
        ls_header-gateentrytime             = ls_gateentry_data-gateentrytime.
        ls_header-gateperson                = ls_gateentry_data-gateperson.
        ls_header-challandate               = ls_gateentry_data-challandate.
        ls_header-pucvalidity               = ls_gateentry_data-pucvalidity.
        ls_header-drivername                = ls_gateentry_data-drivername.
        ls_header-transportername           = ls_gateentry_data-transportername.
        ls_header-supplierinvoicenumber     = ls_gateentry_data-supplierinvoicenumber.
        ls_header-deliverynote              = ls_gateentry_data-deliverynote.
        ls_header-supplierinvoicedate       = ls_gateentry_data-supplierinvoicedate.
        ls_header-transporterinvoicenumber  = ls_gateentry_data-transporterinvoicenumber.
        ls_header-drivermobilenumber        = ls_gateentry_data-drivermobilenumber.
        ls_header-vehicletype               = ls_gateentry_data-vehicletype.
        ls_header-ewaybillnumber            = ls_gateentry_data-ewaybillnumber.
        ls_header-ewaybilldate              = ls_gateentry_data-ewaybilldate.
        ls_header-einvoicenumber            = ls_gateentry_data-einvoicenumber.
        ls_header-einvoicedate              = ls_gateentry_data-einvoicedate.
        ls_header-modeoftransport           = ls_gateentry_data-modeoftransport.
        ls_header-fromdestination           = ls_gateentry_data-fromdestination.
        ls_header-vehiclenumber             = ls_gateentry_data-vehiclenumber.
        ls_header-createdby                 = lv_user.
        ls_header-createdat                 = lv_timestamp.
        ls_header-lastchangedby             = lv_user.
        ls_header-lastchangedat             = lv_timestamp.
        ls_header-locallastchangedat        = lv_timestamp.

        " ---------- Map Items ----------
        LOOP AT ls_gateentry_data-to_itemdata INTO DATA(ls_src_item).
          CLEAR ls_item.
          ls_item-client               = sy-mandt.
          ls_item-gateentrynumber      = ls_src_item-gateentrynumber.
          " PO + Item are part of the table key -> normalise leading zeros
          IF ls_src_item-ponumber IS NOT INITIAL.     " Without PO lines keep a blank PO
            ls_item-purchaseorder      = |{ condense( ls_src_item-ponumber ) ALPHA = IN WIDTH = 10 }|.
          ENDIF.
          " PO item is NUMC 5: '10' must become '00010' (explicit, never '10000')
          ls_item-poitem               = |{ condense( ls_src_item-item ) ALPHA = IN WIDTH = 5 }|.
          " Schedule line is NUMC 4: '2' -> '0002'; blank (Without PO / subcon) -> '0000'
          IF ls_src_item-scheduleline IS NOT INITIAL.
            ls_item-scheduleline       = |{ condense( ls_src_item-scheduleline ) ALPHA = IN WIDTH = 4 }|.
          ENDIF.
          ls_item-purchaseordertype    = ls_src_item-potype.
          ls_item-material             = ls_src_item-material.
          ls_item-materialdescription  = ls_src_item-description.
          ls_item-quantityunit         = ls_src_item-quantityunit.
          ls_item-poquantity           = ls_src_item-poquantity.
          ls_item-scheduledquantity    = ls_src_item-scheduledquantity.
          ls_item-invoicequantity      = ls_src_item-invoicequantity.
          ls_item-balancequantity      = ls_src_item-balancequantity.
          ls_item-receivedquantity     = ls_src_item-receivedquantity.
          ls_item-unitprice            = ls_src_item-unitprice.
          ls_item-total                = ls_src_item-total.
          ls_item-createdby            = lv_user.
          ls_item-createdat            = lv_timestamp.
          ls_item-lastchangedby        = lv_user.
          ls_item-lastchangedat        = lv_timestamp.
          ls_item-locallastchangedat   = lv_timestamp.

          " Same PO + Item + Schedule line twice in one Gate Entry is not allowed (DB key)
          IF line_exists( lt_items[ purchaseorder = ls_item-purchaseorder
                                    poitem        = ls_item-poitem
                                    scheduleline  = ls_item-scheduleline ] ).
            response->set_status( i_code = 400 ).
            response->set_text( |PO { ls_item-purchaseorder } / Item { ls_item-poitem } / Schedule line { ls_item-scheduleline } is selected more than once.| ).
            RETURN.
          ENDIF.

          APPEND ls_item TO lt_items.
        ENDLOOP.

        " ---------- Map Components ----------
        LOOP AT ls_gateentry_data-to_subconcomponentdata INTO DATA(ls_src_comp).
          CLEAR ls_component.
          ls_component-client               = sy-mandt.
          ls_component-indexno              = sy-tabix.
          ls_component-gateentrynumber      = ls_src_comp-gateentrynumber.
          ls_component-componentcode        = ls_src_comp-componentcode.
          IF ls_src_comp-ponumber IS NOT INITIAL.
            ls_component-purchaseorder      = |{ condense( ls_src_comp-ponumber ) ALPHA = IN WIDTH = 10 }|.
          ENDIF.
          IF ls_src_comp-item IS NOT INITIAL.
            ls_component-poitem             = |{ condense( ls_src_comp-item ) ALPHA = IN WIDTH = 5 }|.
          ENDIF.
          ls_component-componentname        = ls_src_comp-componentname.
          ls_component-componentquantity    = ls_src_comp-componentquantity.
          ls_component-unitofmeasure        = ls_src_comp-unitofmeasure.
          ls_component-createdby            = lv_user.
          ls_component-createdat            = lv_timestamp.
          ls_component-lastchangedby        = lv_user.
          ls_component-lastchangedat        = lv_timestamp.
          ls_component-locallastchangedat   = lv_timestamp.

          APPEND ls_component TO lt_components.
        ENDLOOP.

        " ---------- One header row per PO ----------
        " Same header data (vehicle, invoice, gate person...) is repeated per PO.
        " Without PO entries keep ONE header row with a blank PO.
        DATA lt_headers TYPE STANDARD TABLE OF zdt_gateentry_in WITH EMPTY KEY.
        LOOP AT lt_items INTO DATA(ls_hdr_item).
          IF NOT line_exists( lt_headers[ purchaseorder = ls_hdr_item-purchaseorder ] ).
            ls_header-purchaseorder = ls_hdr_item-purchaseorder.
            APPEND ls_header TO lt_headers.
          ENDIF.
        ENDLOOP.
        IF lt_headers IS INITIAL.
          CLEAR ls_header-purchaseorder.
          APPEND ls_header TO lt_headers.
        ENDIF.
        SORT lt_headers BY purchaseorder.

        " Every component must belong to one of the header rows
        LOOP AT lt_components ASSIGNING FIELD-SYMBOL(<ls_comp>).
          IF NOT line_exists( lt_headers[ purchaseorder = <ls_comp>-purchaseorder ] ).
            <ls_comp>-purchaseorder = lt_headers[ 1 ]-purchaseorder.
          ENDIF.
        ENDLOOP.

        " ---------- Persist to Database ----------
        TRY.
            INSERT zdt_gateentry_in FROM TABLE @lt_headers.

            IF lt_items IS NOT INITIAL.
              INSERT zdt_gtentry_item FROM TABLE @lt_items.
            ENDIF.

            IF lt_components IS NOT INITIAL.
              INSERT zdt_gtntry_cmpnt FROM TABLE @lt_components.
            ENDIF.

            COMMIT WORK AND WAIT.

            response->set_status( i_code = 201 ).
            response->set_text( |Gate Entry { ls_header-gateentrynumber } saved successfully ({ lines( lt_headers ) } PO)| ).

          CATCH cx_sy_open_sql_db INTO DATA(lx_dup).
            ROLLBACK WORK.
            response->set_status( i_code = 500 ).
            response->set_text( |Gate Entry { ls_header-gateentrynumber } could not be saved (duplicate entry). | &&
                                |Please refresh and post again. ({ lx_dup->get_text( ) })| ).

          CATCH cx_root INTO DATA(lx_db_error).
            ROLLBACK WORK.
            response->set_status( i_code = 500 ).
            response->set_text( |Database error: { lx_db_error->get_text( ) }| ).
        ENDTRY.

      CATCH cx_root INTO DATA(lx_error).
        response->set_status( i_code = 500 ).
        response->set_text( |Error: { lx_error->get_text( ) }| ).
    ENDTRY.
  ENDMETHOD.


  METHOD if_oo_adt_classrun~main.
    " ONE-TIME MIGRATION after the header key change (Gate Entry + PO).
    " Run once with F9, check the output, then empty this method again.
    "  1) Header row with blank PO but items with POs -> one header row per item PO
    "  2) Header row missing for an item PO           -> add it (copy of header)
    "  3) Component without PO                         -> PO of its header
    SELECT * FROM zdt_gateentry_in INTO TABLE @DATA(lt_hdr).
    SELECT DISTINCT gateentrynumber, purchaseorder FROM zdt_gtentry_item
      WHERE purchaseorder IS NOT INITIAL
      INTO TABLE @DATA(lt_item_po).

    LOOP AT lt_item_po INTO DATA(ls_ipo).
      IF line_exists( lt_hdr[ gateentrynumber = ls_ipo-gateentrynumber
                              purchaseorder   = ls_ipo-purchaseorder ] ).
        CONTINUE.
      ENDIF.
      " take any existing header row of this gate entry as template
      READ TABLE lt_hdr INTO DATA(ls_tmpl) WITH KEY gateentrynumber = ls_ipo-gateentrynumber.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      ls_tmpl-purchaseorder = ls_ipo-purchaseorder.
      INSERT zdt_gateentry_in FROM @ls_tmpl.
      APPEND ls_tmpl TO lt_hdr.
      out->write( |Added header { ls_ipo-gateentrynumber } / { ls_ipo-purchaseorder }| ).
    ENDLOOP.

    " remove blank-PO header rows of gate entries that now have PO rows
    LOOP AT lt_hdr INTO DATA(ls_blank) WHERE purchaseorder IS INITIAL.
      IF line_exists( lt_item_po[ gateentrynumber = ls_blank-gateentrynumber ] ).
        DELETE FROM zdt_gateentry_in
          WHERE gateentrynumber = @ls_blank-gateentrynumber
            AND purchaseorder   = @space.
        out->write( |Removed blank-PO header { ls_blank-gateentrynumber }| ).
      ENDIF.
    ENDLOOP.

    " components without PO -> PO of the (first) header row
    SELECT * FROM zdt_gtntry_cmpnt WHERE purchaseorder IS INITIAL INTO TABLE @DATA(lt_cmp).
    LOOP AT lt_cmp INTO DATA(ls_cmp).
      SELECT SINGLE purchaseorder FROM zdt_gateentry_in
        WHERE gateentrynumber = @ls_cmp-gateentrynumber
          AND purchaseorder  <> @space
        INTO @DATA(lv_po).
      IF sy-subrc = 0.
        UPDATE zdt_gtntry_cmpnt SET purchaseorder = @lv_po
          WHERE indexno         = @ls_cmp-indexno
            AND gateentrynumber = @ls_cmp-gateentrynumber
            AND componentcode   = @ls_cmp-componentcode.
        out->write( |Component { ls_cmp-gateentrynumber } / { ls_cmp-componentcode } -> PO { lv_po }| ).
      ENDIF.
    ENDLOOP.

    COMMIT WORK.
    out->write( 'Migration finished.' ).
  ENDMETHOD.
ENDCLASS.
