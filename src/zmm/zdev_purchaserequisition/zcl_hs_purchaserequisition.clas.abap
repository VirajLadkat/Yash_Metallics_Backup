CLASS zcl_hs_purchaserequisition DEFINITION
  PUBLIC
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_http_service_extension .

    "=== STRUCTURES FIRST ===
    TYPES: BEGIN OF ty_pracctassgmt,
             purchasereqnacctassgmtnumber TYPE string,
             salesorder           TYPE string,
             salesorderitem       TYPE string,
             costcenter           TYPE string,
             glaccount            TYPE string,
             wbselement           TYPE string,
             masterfixedasset     TYPE string,
             fixedasset           TYPE string,
             orderid              TYPE string,
             profitabilitysegment TYPE string,
           END OF ty_pracctassgmt.

    TYPES: BEGIN OF ty_delivaddr,
             addressid            TYPE string,
*             addressreferencetype TYPE string,
             cityname             TYPE string,
             country              TYPE string,
             postalcode           TYPE string,
             region               TYPE string,
             streetname           TYPE string,
             housenumber          TYPE string,
             businesspartnername1 TYPE string,
             businesspartnername2 TYPE string,
           END OF ty_delivaddr.

    TYPES: BEGIN OF ty_pritemtext,
             language      TYPE string,
             plainlongtext TYPE string,
           END OF ty_pritemtext.

    "=== TABLE TYPES AFTER BASE STRUCTURES ===
    TYPES tt_pracctassgmt TYPE STANDARD TABLE OF ty_pracctassgmt WITH EMPTY KEY.
    TYPES tt_delivaddr    TYPE STANDARD TABLE OF ty_delivaddr    WITH EMPTY KEY.
    TYPES tt_pritemtext   TYPE STANDARD TABLE OF ty_pritemtext   WITH EMPTY KEY.

    "=== NOW USE TABLE TYPES ===
    TYPES: BEGIN OF ty_pritem,
             purchaserequisitionitem        TYPE string,
             purchaserequisitionitemtext    TYPE string,
             accountassignmentcategory      TYPE string,
             purchasingdocumentitemcategory TYPE string,
             material                       TYPE string,
             materialgroup                  TYPE string,
             requestedquantity              TYPE p LENGTH 10 DECIMALS 3,
             baseunit                       TYPE string,
             baseunitisocode                TYPE string,
             purreqnpricequantity           TYPE p LENGTH 10 DECIMALS 3,
             purchasingorganization         TYPE string,
             purchasinggroup                TYPE string,
             plant                          TYPE string,
             supplyingplant                 TYPE string,
             storagelocation                TYPE string,
             purchasinginforecord           TYPE string,
             supplier                       TYPE string,
             fixedsupplier                  TYPE string,
             requisitionername              TYPE string,
             purchasecontract               TYPE string,
             purchasecontractitem           TYPE string,
             suppliermaterialnumber         TYPE string,
             requirementtracking            TYPE string,
             producttypecode                TYPE string,
             batch                          TYPE string,
             materialrevisionlevel          TYPE string,
             taxcode                        TYPE string,
             purchaseorderpricetype         TYPE string,
             materialplanneddeliverydurn    TYPE i,
             materialgoodsreceiptduration   TYPE i,
             goodsreceiptisnonvaluated      TYPE string,
             goodsreceiptisexpected         TYPE string,
             invoiceisexpected              TYPE string,
             deliverydate                   TYPE string,
             delivdatecategory              TYPE string,
             purreqnorigin                  TYPE string,
             companycode                    TYPE string,
             purchaserequisitionprice       TYPE p LENGTH 10 DECIMALS 3,
             purreqnitemcurrency            TYPE string,
             performanceperiodstartdate    TYPE string,
             performanceperiodenddate      TYPE string,
             manualdeliveryaddressisassigne TYPE abap_bool,
             _purchasereqnacctassgmt        TYPE tt_pracctassgmt,
             _purreqnitmdeliveryaddress     TYPE tt_delivaddr,
             _purreqnitemtext               TYPE tt_pritemtext,
           END OF ty_pritem.

    TYPES tt_pritem TYPE STANDARD TABLE OF ty_pritem WITH EMPTY KEY.

    TYPES: BEGIN OF ty_payload,
             purchaserequisition      TYPE string,
             purchaserequisitiontype  TYPE string,
             purreqndescription       TYPE string,
             purreqnheadernote        TYPE string,
             sourcedetermination      TYPE string,
             purreqndoonlyvalidation  TYPE string,
             _purchaserequisitionitem TYPE tt_pritem,
           END OF ty_payload.

  PROTECTED SECTION.
  PRIVATE SECTION.

    METHODS update_purchase_requisition
      IMPORTING
        is_request TYPE ty_payload
      EXPORTING
        ev_message TYPE string
        ev_success TYPE abap_bool.

ENDCLASS.



CLASS ZCL_HS_PURCHASEREQUISITION IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_error_msg     TYPE string,
          lv_msg_text      TYPE string,
          lv_formatted_msg TYPE string.

    DATA: wa_req TYPE ty_payload .
    TRY.
        TRY.
            DATA(lv_payload) = request->get_text( ).
            xco_cp_json=>data->from_string( lv_payload )->write_to( REF #( wa_req ) ).


                IF wa_req-purchaserequisition IS NOT INITIAL.

                  DATA:
                    lv_update_message TYPE string,
                    lv_update_success TYPE abap_bool.

                  me->update_purchase_requisition(
                    EXPORTING
                      is_request = wa_req
                    IMPORTING
                      ev_message = lv_update_message
                      ev_success = lv_update_success
                  ).

                  IF lv_update_success = abap_true.

                    response->set_status(
                      i_code = 200
                    ).

                    response->set_text(
                      lv_update_message
                    ).

                  ELSE.

                    response->set_status(
                      i_code = 400
                    ).

                    response->set_text(
                      lv_update_message
                    ).

                  ENDIF.

                  RETURN.

                ENDIF.



            response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
            response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

          CATCH cx_root INTO DATA(lx_root).
            DATA(lv_exc_class) = cl_abap_typedescr=>describe_by_object_ref( lx_root )->get_relative_name( ).
            response->set_status( i_code = 400 ).
            response->set_text( |Exception class: { lv_exc_class } | &&
                                 |Text: { lx_root->get_text( ) } | &&
                                 |Longtext: { lx_root->get_longtext( ) }| ).
            RETURN.
        ENDTRY.

        DATA: lt_header TYPE TABLE FOR CREATE i_purchaserequisitiontp,
              lt_item TYPE TABLE FOR CREATE i_purchaserequisitiontp\_purchaserequisitionitem,
              lt_acctassgmt TYPE TABLE FOR CREATE i_purchasereqnitemtp\_purchasereqnacctassgmt,
              lt_delivaddr TYPE TABLE FOR CREATE i_purchasereqnitemtp\_purchasereqndelivaddress,
              lt_itemtext TYPE TABLE FOR CREATE i_purchasereqnitemtp\_purchasereqnitemtext.

        DATA: ls_header      LIKE LINE OF lt_header,
              ls_item        LIKE LINE OF lt_item,
              ls_target      LIKE LINE OF ls_item-%target,
              ls_acctassgmt  LIKE LINE OF lt_acctassgmt,
              ls_acct_target LIKE LINE OF ls_acctassgmt-%target,
              ls_delivaddr   LIKE LINE OF lt_delivaddr,
              ls_addr_target LIKE LINE OF ls_delivaddr-%target,
              ls_itemtext    LIKE LINE OF lt_itemtext,
              ls_text_target LIKE LINE OF ls_itemtext-%target.

        CLEAR ls_header.

        ls_header-%cid = 'PR_001'.

        ls_header-purchaserequisitiontype = wa_req-purchaserequisitiontype.
        ls_header-purreqndescription      = wa_req-purreqndescription.
*        ls_header-purreqnheadernote       = wa_req-purreqnheadernote.
        ls_header-sourcedetermination     = wa_req-sourcedetermination.
        ls_header-purreqndoonlyvalidation = wa_req-purreqndoonlyvalidation.

        ls_header-%control-purchaserequisitiontype = cl_abap_behv=>flag_changed.
        ls_header-%control-purreqndescription      = cl_abap_behv=>flag_changed.
*        ls_header-%control-PurReqnHeaderNote       = cl_abap_behv=>flag_changed.
        ls_header-%control-sourcedetermination     = cl_abap_behv=>flag_changed.
        ls_header-%control-purreqndoonlyvalidation = cl_abap_behv=>flag_changed.

        APPEND ls_header TO lt_header.

        CLEAR ls_item.
        ls_item-%cid_ref = 'PR_001'.

        DATA(lv_index) = 0.

        LOOP AT wa_req-_purchaserequisitionitem INTO DATA(ls_pritem).
          lv_index += 1.
          CLEAR ls_target.

          ls_target-%cid = |PR_ITEM_{ lv_index }|.
          ls_target-purchaserequisitionitem = ls_pritem-purchaserequisitionitem.
          ls_target-purchaserequisitionitemtext = ls_pritem-purchaserequisitionitemtext.
          ls_target-accountassignmentcategory = ls_pritem-accountassignmentcategory.
          ls_target-purchasingdocumentitemcategory = ls_pritem-purchasingdocumentitemcategory.
          ls_target-material = ls_pritem-material.
          ls_target-materialgroup = ls_pritem-materialgroup.
          ls_target-requestedquantity = ls_pritem-requestedquantity.
          ls_target-baseunit = ls_pritem-baseunit.
          ls_target-purreqnpricequantity = ls_pritem-purreqnpricequantity.
          ls_target-purchasingorganization = ls_pritem-purchasingorganization.
          ls_target-purchasinggroup = ls_pritem-purchasinggroup.
          ls_target-plant = ls_pritem-plant.
          ls_target-supplyingplant = ls_pritem-supplyingplant.
          ls_target-storagelocation = ls_pritem-storagelocation.
          ls_target-purchasinginforecord = ls_pritem-purchasinginforecord.
          ls_target-supplier = ls_pritem-supplier.
          ls_target-fixedsupplier = ls_pritem-fixedsupplier.
          ls_target-requisitionername = ls_pritem-requisitionername.
          ls_target-purchasecontract = ls_pritem-purchasecontract.
          ls_target-purchasecontractitem = ls_pritem-purchasecontractitem.
          ls_target-suppliermaterialnumber = ls_pritem-suppliermaterialnumber.
          ls_target-requirementtracking = ls_pritem-requirementtracking.
          ls_target-producttypecode = ls_pritem-producttypecode.
          ls_target-batch = ls_pritem-batch.
          ls_target-materialrevisionlevel = ls_pritem-materialrevisionlevel.
          ls_target-taxcode = ls_pritem-taxcode.
          ls_target-purchaseorderpricetype = ls_pritem-purchaseorderpricetype.
          ls_target-materialplanneddeliverydurn = ls_pritem-materialplanneddeliverydurn.
          ls_target-materialgoodsreceiptduration = ls_pritem-materialgoodsreceiptduration.
          ls_target-goodsreceiptisnonvaluated = ls_pritem-goodsreceiptisnonvaluated.
*          ls_target-manualdeliveryaddressisassigne = ls_pritem-manualdeliveryaddressisassigne.
*          ls_target-goodsreceiptisexpected = ls_pritem-goodsreceiptisexpected.
          ls_target-goodsreceiptisexpected = COND #(
              WHEN ls_pritem-goodsreceiptisexpected = 'true'
                OR ls_pritem-goodsreceiptisexpected = abap_true
              THEN abap_true
              ELSE abap_false
            ).
*          ls_target-invoiceisexpected = ls_pritem-invoiceisexpected.
        ls_target-goodsreceiptisnonvaluated = COND #(
            WHEN ls_pritem-goodsreceiptisnonvaluated = 'true'
              OR ls_pritem-goodsreceiptisnonvaluated = abap_true
            THEN abap_true
            ELSE abap_false
          ).

        ls_target-goodsreceiptisexpected = COND #(
            WHEN ls_pritem-goodsreceiptisexpected = 'true'
              OR ls_pritem-goodsreceiptisexpected = abap_true
            THEN abap_true
            ELSE abap_false
          ).

        ls_target-invoiceisexpected = COND #(
            WHEN ls_pritem-invoiceisexpected = 'true'
              OR ls_pritem-invoiceisexpected = abap_true
            THEN abap_true
            ELSE abap_false
          ).

          IF ls_pritem-deliverydate CS '-'.
            ls_target-deliverydate = replace( val = ls_pritem-deliverydate sub = '-' with = '' occ = 0 ).
          ELSE.
            ls_target-deliverydate = ls_pritem-deliverydate.
          ENDIF.
          ls_target-delivdatecategory = ls_pritem-delivdatecategory.
          ls_target-purreqnorigin = ls_pritem-purreqnorigin.
          ls_target-companycode = ls_pritem-companycode.
          ls_target-purchaserequisitionprice = ls_pritem-purchaserequisitionprice.
          ls_target-purreqnitemcurrency = ls_pritem-purreqnitemcurrency.


          IF ls_pritem-performanceperiodstartdate IS NOT INITIAL.
            IF ls_pritem-performanceperiodstartdate CS '-'.
              ls_target-performanceperiodstartdate = replace(
                val = ls_pritem-performanceperiodstartdate
                sub = '-'
                with = ''
                occ = 0
              ).
            ELSE.
              ls_target-performanceperiodstartdate = ls_pritem-performanceperiodstartdate.
            ENDIF.
          ENDIF.

          IF ls_pritem-performanceperiodenddate IS NOT INITIAL.
            IF ls_pritem-performanceperiodenddate CS '-'.
              ls_target-performanceperiodenddate = replace(
                val = ls_pritem-performanceperiodenddate
                sub = '-'
                with = ''
                occ = 0
              ).
            ELSE.
              ls_target-performanceperiodenddate = ls_pritem-performanceperiodenddate.
            ENDIF.
          ENDIF.



          ls_target-%control-purchaserequisitionitem         = cl_abap_behv=>flag_changed.
          ls_target-%control-purchaserequisitionitemtext     = cl_abap_behv=>flag_changed.
          ls_target-%control-accountassignmentcategory       = cl_abap_behv=>flag_changed.
          ls_target-%control-purchasingdocumentitemcategory  = cl_abap_behv=>flag_changed.
          ls_target-%control-material                        = cl_abap_behv=>flag_changed.
          ls_target-%control-materialgroup                   = cl_abap_behv=>flag_changed.
          ls_target-%control-requestedquantity                = cl_abap_behv=>flag_changed.
          ls_target-%control-baseunit                         = cl_abap_behv=>flag_changed.
          ls_target-%control-purreqnpricequantity             = cl_abap_behv=>flag_changed.
          ls_target-%control-purchasingorganization           = cl_abap_behv=>flag_changed.
          ls_target-%control-purchasinggroup                  = cl_abap_behv=>flag_changed.
          ls_target-%control-plant                            = cl_abap_behv=>flag_changed.
          ls_target-%control-supplyingplant                   = cl_abap_behv=>flag_changed.
          ls_target-%control-storagelocation                  = cl_abap_behv=>flag_changed.
          ls_target-%control-purchasinginforecord             = cl_abap_behv=>flag_changed.
          ls_target-%control-supplier                         = cl_abap_behv=>flag_changed.
          ls_target-%control-fixedsupplier                    = cl_abap_behv=>flag_changed.
          ls_target-%control-requisitionername                = cl_abap_behv=>flag_changed.
          ls_target-%control-purchasecontract                 = cl_abap_behv=>flag_changed.
          ls_target-%control-purchasecontractitem             = cl_abap_behv=>flag_changed.
          ls_target-%control-suppliermaterialnumber           = cl_abap_behv=>flag_changed.
          ls_target-%control-requirementtracking              = cl_abap_behv=>flag_changed.
          ls_target-%control-producttypecode                  = cl_abap_behv=>flag_changed.
          ls_target-%control-batch                            = cl_abap_behv=>flag_changed.
          ls_target-%control-materialrevisionlevel            = cl_abap_behv=>flag_changed.
          ls_target-%control-taxcode                          = cl_abap_behv=>flag_changed.
          ls_target-%control-purchaseorderpricetype           = cl_abap_behv=>flag_changed.
          ls_target-%control-materialplanneddeliverydurn      = cl_abap_behv=>flag_changed.
          ls_target-%control-materialgoodsreceiptduration     = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsreceiptisnonvaluated        = cl_abap_behv=>flag_changed.
          ls_target-%control-goodsreceiptisexpected           = cl_abap_behv=>flag_changed.
          ls_target-%control-invoiceisexpected                = cl_abap_behv=>flag_changed.
          ls_target-%control-deliverydate                     = cl_abap_behv=>flag_changed.
          ls_target-%control-delivdatecategory                = cl_abap_behv=>flag_changed.
          ls_target-%control-purreqnorigin                    = cl_abap_behv=>flag_changed.
          ls_target-%control-companycode                      = cl_abap_behv=>flag_changed.
          ls_target-%control-purchaserequisitionprice         = cl_abap_behv=>flag_changed.
          ls_target-%control-purreqnitemcurrency              = cl_abap_behv=>flag_changed.
          ls_target-%control-performanceperiodstartdate = cl_abap_behv=>flag_changed.
          ls_target-%control-performanceperiodenddate   = cl_abap_behv=>flag_changed.



          APPEND ls_target TO ls_item-%target.

          " ------------------------------------------------------------
          " Account assignment (THIS is what was missing before -
          " without this block, GLAccount / CostCenter / WBSElement etc.
          " sent from the frontend are parsed into wa_req and then
          " silently dropped, so RAP raises "Enter G/L Account").
          " ------------------------------------------------------------
          IF ls_pritem-_purchasereqnacctassgmt IS NOT INITIAL.
            CLEAR ls_acctassgmt.
            ls_acctassgmt-%cid_ref = ls_target-%cid.

            LOOP AT ls_pritem-_purchasereqnacctassgmt INTO DATA(ls_acct).
              CLEAR ls_acct_target.
              ls_acct_target-%cid                 = |PR_ACCT_{ lv_index }_{ sy-tabix }|.
              ls_acct_target-salesorder           = ls_acct-salesorder.
              ls_acct_target-salesorderitem       = ls_acct-salesorderitem.
*              ls_acct_target-costcenter           = ls_acct-costcenter.
             ls_acct_target-costcenter            = |{ ls_acct-costcenter ALPHA = IN }|.
              ls_acct_target-glaccount            = |{ ls_acct-glaccount ALPHA = IN }|.
              ls_acct_target-WBSElementExternalID           = ls_acct-wbselement.
*              ls_acct_target-masterfixedasset     = ls_acct-masterfixedasset.
              ls_acct_target-masterfixedasset = |{ ls_acct-masterfixedasset ALPHA = IN }|.
              ls_acct_target-fixedasset           = ls_acct-fixedasset.
              ls_acct_target-orderid              = ls_acct-orderid.
*             ls_acct_target-ProfitabilitySegment = ls_acct-profitabilitysegment.

              ls_acct_target-%control-salesorder           = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-salesorderitem       = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-costcenter           = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-glaccount            = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-WBSElementExternalID           = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-masterfixedasset     = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-fixedasset           = cl_abap_behv=>flag_changed.
              ls_acct_target-%control-orderid              = cl_abap_behv=>flag_changed.
*              ls_acct_target-%control-ProfitabilitySegment = cl_abap_behv=>flag_changed.
              APPEND ls_acct_target TO ls_acctassgmt-%target.
            ENDLOOP.

            APPEND ls_acctassgmt TO lt_acctassgmt.
          ENDIF.

          " ------------------------------------------------------------
          " Delivery address
          " ------------------------------------------------------------
          IF ls_pritem-_purreqnitmdeliveryaddress IS NOT INITIAL.
            CLEAR ls_delivaddr.
            ls_delivaddr-%cid_ref = ls_target-%cid.

            LOOP AT ls_pritem-_purreqnitmdeliveryaddress INTO DATA(ls_addr).
              CLEAR ls_addr_target.
              ls_addr_target-%cid        = |PR_ADDR_{ lv_index }_{ sy-tabix }|.
*              ls_addr_target-addressid   = ls_addr-addressid.
              ls_addr_target-cityname    = ls_addr-cityname.
              ls_addr_target-country     = ls_addr-country.
              ls_addr_target-postalcode  = ls_addr-postalcode.
              ls_addr_target-region      = ls_addr-region.
              ls_addr_target-streetname  = ls_addr-streetname.
              ls_addr_target-housenumber = ls_addr-housenumber.

*               ls_addr_target-addressreferencetype = ls_addr-addressreferencetype.
              ls_addr_target-businesspartnername1 = ls_addr-businesspartnername1.
              ls_addr_target-businesspartnername2 = ls_addr-businesspartnername2.

*              ls_addr_target-%control-addressid   = cl_abap_behv=>flag_changed.
              ls_addr_target-%control-cityname    = cl_abap_behv=>flag_changed.
              ls_addr_target-%control-country     = cl_abap_behv=>flag_changed.
              ls_addr_target-%control-postalcode  = cl_abap_behv=>flag_changed.
              ls_addr_target-%control-region      = cl_abap_behv=>flag_changed.
              ls_addr_target-%control-streetname  = cl_abap_behv=>flag_changed.
              ls_addr_target-%control-housenumber = cl_abap_behv=>flag_changed.

              APPEND ls_addr_target TO ls_delivaddr-%target.
            ENDLOOP.

            APPEND ls_delivaddr TO lt_delivaddr.
          ENDIF.

          " ------------------------------------------------------------
          " Item long text
          " ------------------------------------------------------------
          IF ls_pritem-_purreqnitemtext IS NOT INITIAL.
            CLEAR ls_itemtext.
            ls_itemtext-%cid_ref = ls_target-%cid.

            LOOP AT ls_pritem-_purreqnitemtext INTO DATA(ls_text).
              CLEAR ls_text_target.
              ls_text_target-%cid          = |PR_TEXT_{ lv_index }_{ sy-tabix }|.
              ls_text_target-language      = ls_text-language.
              ls_text_target-plainlongtext = ls_text-plainlongtext.

              ls_text_target-%control-language      = cl_abap_behv=>flag_changed.
              ls_text_target-%control-plainlongtext = cl_abap_behv=>flag_changed.

              APPEND ls_text_target TO ls_itemtext-%target.
            ENDLOOP.

            APPEND ls_itemtext TO lt_itemtext.
          ENDIF.

        ENDLOOP.
        APPEND ls_item TO lt_item.

        TRY.
            MODIFY ENTITIES OF i_purchaserequisitiontp
              ENTITY purchaserequisition
                CREATE FROM lt_header
                CREATE BY \_purchaserequisitionitem FROM lt_item
              ENTITY purchaserequisitionitem
                CREATE BY \_PurchaseReqnAcctAssgmt FROM lt_acctassgmt
                CREATE BY \_PurchaseReqnDelivAddress   FROM lt_delivaddr
                CREATE BY \_PurchaseReqnItemText FROM lt_itemtext

              MAPPED   DATA(ls_create_mapped)
              FAILED   DATA(ls_create_failed)
              REPORTED DATA(ls_create_reported).

          CATCH cx_root INTO lx_root.
            lv_msg_text = lx_root->get_longtext( ).
        ENDTRY.

        IF ls_create_failed IS INITIAL.
          COMMIT ENTITIES
           RESPONSE OF i_purchaserequisitiontp
           FAILED DATA(commit_failed)
           REPORTED DATA(commit_reported).

          IF commit_failed IS INITIAL.
            LOOP AT commit_reported-purchaserequisition
                         INTO DATA(ls_suc_header_msg).
              IF ls_suc_header_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_suc_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
              ENDIF.
            ENDLOOP.

            response->set_status( i_code = 201 ).
            response->set_text( lv_msg_text ).
          ELSE.

            CLEAR lv_error_msg.

            LOOP AT commit_reported-purchaserequisition
                 INTO DATA(ls_header_msg).
              IF ls_header_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg =
                  |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            LOOP AT commit_reported-purchaserequisitionitem
                 INTO DATA(ls_item_msg).
              IF ls_item_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg =
                  |{ lv_error_msg }Item { ls_item_msg-purchaserequisitionitem } Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            LOOP AT commit_reported-purreqnitmaccountassignment INTO DATA(ls_com_acct_msg).
              IF ls_com_acct_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_com_acct_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Account Assignment Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            LOOP AT commit_reported-purreqnitmdeliveryaddress INTO DATA(ls_com_addr_msg).
              IF ls_com_addr_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_com_addr_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Delivery Address Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            LOOP AT commit_reported-purchaserequisitionitemtext INTO DATA(ls_com_text_msg).
              IF ls_com_text_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_com_text_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Item Text Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            response->set_status( i_code = 500 ).
            response->set_text( lv_error_msg ).
          ENDIF.
        ELSE.

          CLEAR lv_error_msg.

          LOOP AT ls_create_reported-purchaserequisition INTO DATA(ls_mod_header_msg).
            IF ls_mod_header_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-purchaserequisitionitem
                 INTO DATA(ls_mod_item_msg).
              IF ls_mod_item_msg-%msg IS NOT INITIAL.
                TRY.
                    lv_msg_text = ls_mod_item_msg-%msg->if_message~get_text( ).
                  CATCH cx_root INTO lx_root.
                    lv_msg_text = lx_root->get_longtext( ).
                ENDTRY.
                lv_error_msg = |{ lv_error_msg }Item { ls_mod_item_msg-purchaserequisitionitem } Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
           ENDLOOP.

           LOOP AT ls_create_reported-purreqnitmaccountassignment INTO DATA(ls_mod_acct_msg).
            IF ls_mod_acct_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_acct_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Account Assignment Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-purreqnitmdeliveryaddress INTO DATA(ls_mod_addr_msg).
            IF ls_mod_addr_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_addr_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Delivery Address Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          LOOP AT ls_create_reported-purchaserequisitionitemtext INTO DATA(ls_mod_text_msg).
            IF ls_mod_text_msg-%msg IS NOT INITIAL.
              TRY.
                  lv_msg_text = ls_mod_text_msg-%msg->if_message~get_text( ).
                CATCH cx_root INTO lx_root.
                  lv_msg_text = lx_root->get_longtext( ).
              ENDTRY.
              lv_error_msg = |{ lv_error_msg }Item Text Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          response->set_status( i_code = 500 ).
          response->set_text( lv_error_msg ).
        ENDIF.

      CATCH cx_root INTO lx_root.
        lv_msg_text = lx_root->get_longtext( ).
        response->set_status( i_code = 500 ).
        response->set_text( lv_error_msg ).

    ENDTRY.

  ENDMETHOD.


METHOD update_purchase_requisition.

  DATA:
    lv_pr       TYPE c LENGTH 10,
    lv_item     TYPE c LENGTH 5,
    lv_message  TYPE string.

  DATA:
    lt_read_failed       TYPE RESPONSE FOR FAILED i_purchaserequisitiontp,
    lt_read_reported     TYPE RESPONSE FOR REPORTED i_purchaserequisitiontp,
    lt_item_failed       TYPE RESPONSE FOR FAILED i_purchaserequisitiontp,
    lt_item_reported     TYPE RESPONSE FOR REPORTED i_purchaserequisitiontp,
    lt_account_failed    TYPE RESPONSE FOR FAILED i_purchaserequisitiontp,
    lt_account_reported  TYPE RESPONSE FOR REPORTED i_purchaserequisitiontp,
    lt_address_failed    TYPE RESPONSE FOR FAILED i_purchaserequisitiontp,
    lt_address_reported  TYPE RESPONSE FOR REPORTED i_purchaserequisitiontp,
    lt_verify_failed     TYPE RESPONSE FOR FAILED i_purchaserequisitiontp,
    lt_verify_reported   TYPE RESPONSE FOR REPORTED i_purchaserequisitiontp,
    lt_commit_failed     TYPE RESPONSE FOR FAILED LATE i_purchaserequisitiontp,
    lt_commit_reported   TYPE RESPONSE FOR REPORTED LATE i_purchaserequisitiontp.

  " -- Added for generic REPORTED message extraction (step 6) --
  DATA:
    lo_reported_descr TYPE REF TO cl_abap_structdescr,
    ls_reported_comp  TYPE abap_compdescr,
    lt_all_messages   TYPE string_table.

  FIELD-SYMBOLS:
    <lt_msg_tab>  TYPE ANY TABLE,
    <ls_msg_row>  TYPE any,
    <lv_msgid>    TYPE any,
    <lv_msgno>    TYPE any,
    <lv_msgty>    TYPE any,
    <lv_msgv1>    TYPE any,
    <lv_msgv2>    TYPE any,
    <lv_msgv3>    TYPE any,
    <lv_msgv4>    TYPE any.

  CLEAR:
    ev_message,
    ev_success.

  IF is_request-purchaserequisition IS INITIAL.
    ev_success = abap_false.
    ev_message = 'PurchaseRequisition is mandatory'.
    RETURN.
  ENDIF.

  IF is_request-_purchaserequisitionitem IS INITIAL.
    ev_success = abap_false.
    ev_message = 'PurchaseRequisitionItem is mandatory'.
    RETURN.
  ENDIF.

  DATA(lv_count) = lines( is_request-_purchaserequisitionitem ).

  " Process all items
  LOOP AT is_request-_purchaserequisitionitem
       INTO DATA(ls_pritem).

    IF ls_pritem-purchaserequisitionitem IS INITIAL.
      ev_success = abap_false.
      ev_message = 'PurchaseRequisitionItem is mandatory'.
      RETURN.
    ENDIF.

    CLEAR:
      lv_pr,
      lv_item,
      lt_read_failed,
      lt_read_reported,
      lt_item_failed,
      lt_item_reported,
      lt_account_failed,
      lt_account_reported,
      lt_address_failed,
      lt_address_reported,
      lt_verify_failed,
      lt_verify_reported,
      lt_commit_failed,
      lt_commit_reported.

    lv_pr   = |{ is_request-purchaserequisition ALPHA = IN }|.
    lv_item = |{ ls_pritem-purchaserequisitionitem ALPHA = IN }|.

    "--------------------------------------------------------------
    " 1) READ item
    "--------------------------------------------------------------
    TRY.

        READ ENTITIES OF i_purchaserequisitiontp
          ENTITY purchaserequisitionitem
          ALL FIELDS
          WITH VALUE #(
            (
              purchaserequisition     = lv_pr
              purchaserequisitionitem = lv_item
            )
          )
          RESULT DATA(lt_read_result)
          FAILED lt_read_failed
          REPORTED lt_read_reported.

      CATCH cx_root INTO DATA(lx_read).

        ev_success = abap_false.
        ev_message = |Read exception. PR={ lv_pr }, Item={ lv_item }.|.

        lv_message = lx_read->get_text( ).
        IF lv_message IS INITIAL.
          lv_message = lx_read->get_longtext( ).
        ENDIF.

        IF lv_message IS NOT INITIAL.
          ev_message =
            |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
        ENDIF.

        RETURN.

    ENDTRY.

    IF lt_read_failed IS NOT INITIAL OR
       lt_read_result IS INITIAL.

      ev_success = abap_false.
      ev_message =
        |Purchase Requisition item not found. PR={ lv_pr }, Item={ lv_item }.|.

      LOOP AT lt_read_reported-purchaserequisitionitem
           INTO DATA(ls_read_msg).

        IF ls_read_msg-%msg IS BOUND.
          lv_message = ls_read_msg-%msg->if_message~get_text( ).
          IF lv_message IS NOT INITIAL.
            ev_message =
              |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
          ENDIF.
        ENDIF.

      ENDLOOP.

      RETURN.

    ENDIF.

    "--------------------------------------------------------------
    " 2) DeliveryDate validation
    "--------------------------------------------------------------
    DATA: lv_delivery_date TYPE d,
          lv_min_date      TYPE d.

    CLEAR lv_delivery_date.

    IF ls_pritem-deliverydate IS NOT INITIAL.
      DATA(lv_date_str) = ls_pritem-deliverydate.
      REPLACE ALL OCCURRENCES OF '-' IN lv_date_str WITH ''.

      IF strlen( lv_date_str ) <> 8.
        ev_success = abap_false.
        ev_message =
          |Delivery date must be in YYYY-MM-DD format. Received: { ls_pritem-deliverydate }.|.
        RETURN.
      ENDIF.

      lv_delivery_date = lv_date_str.
      lv_min_date      = sy-datum.

      IF lv_delivery_date < lv_min_date.
        ev_success = abap_false.
        ev_message =
          |Delivery date { lv_delivery_date DATE = USER } is in the past. Please provide a date >= { lv_min_date DATE = USER }.|.
        RETURN.
      ENDIF.
    ENDIF.

    "--------------------------------------------------------------
    " 3) UPDATE item
    "--------------------------------------------------------------
    CLEAR:
      lt_item_failed,
      lt_item_reported.

    TRY.

        MODIFY ENTITIES OF i_purchaserequisitiontp
          ENTITY purchaserequisitionitem
          UPDATE
          SET FIELDS WITH VALUE #(
            (
              purchaserequisition          = lv_pr
              purchaserequisitionitem      = lv_item

              purchaserequisitionitemtext  = ls_pritem-purchaserequisitionitemtext
              requestedquantity            = ls_pritem-requestedquantity
              baseunit                     = ls_pritem-baseunit
              material                     = ls_pritem-material
              materialgroup                = ls_pritem-materialgroup
              plant                        = ls_pritem-plant
              storagelocation              = ls_pritem-storagelocation
              supplyingplant               = ls_pritem-supplyingplant
              purchasinggroup              = ls_pritem-purchasinggroup
              purchasingorganization       = ls_pritem-purchasingorganization
              supplier                     = ls_pritem-supplier
              fixedsupplier                = ls_pritem-fixedsupplier
              accountassignmentcategory    = ls_pritem-accountassignmentcategory
              deliverydate                 = lv_delivery_date
              purchaserequisitionprice     = ls_pritem-purchaserequisitionprice
              purreqnitemcurrency          = ls_pritem-purreqnitemcurrency
              delivdatecategory            = ls_pritem-DelivDateCategory
              purchasingdocumentitemcategory = ls_pritem-PurchasingDocumentItemCategory
            )
          )
          FAILED lt_item_failed
          REPORTED lt_item_reported.

      CATCH cx_root INTO DATA(lx_item_update).

        ev_success = abap_false.
        ev_message =
          |Item update exception. PR={ lv_pr }, Item={ lv_item }.|.

        lv_message = lx_item_update->get_text( ).
        IF lv_message IS INITIAL.
          lv_message = lx_item_update->get_longtext( ).
        ENDIF.

        IF lv_message IS NOT INITIAL.
          ev_message =
            |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
        ENDIF.

        RETURN.

    ENDTRY.

    IF lt_item_failed IS NOT INITIAL.

      ev_success = abap_false.
      CLEAR ev_message.

      LOOP AT lt_item_reported-purchaserequisitionitem
           INTO DATA(ls_item_msg).

        IF ls_item_msg-%msg IS BOUND.
          lv_message = ls_item_msg-%msg->if_message~get_text( ).

          IF ev_message IS INITIAL.
            ev_message = lv_message.
          ELSE.
            ev_message =
              |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
          ENDIF.
        ENDIF.

      ENDLOOP.

      IF ev_message IS INITIAL.
        ev_message = |Item update failed. PR={ lv_pr }, Item={ lv_item }.|.
      ENDIF.

      RETURN.

    ENDIF.

    "--------------------------------------------------------------
    " 4) UPDATE account assignments (if any)
    "--------------------------------------------------------------
    LOOP AT ls_pritem-_purchasereqnacctassgmt
         INTO DATA(ls_account).

      IF ls_account-purchasereqnacctassgmtnumber IS INITIAL.
        ev_success = abap_false.
        ev_message =
          |PurchaseReqnAcctAssgmtNumber is mandatory for account assignment update. PR={ lv_pr }, Item={ lv_item }.|.
        RETURN.
      ENDIF.

      CLEAR:
        lt_account_failed,
        lt_account_reported.

      TRY.

          IF ls_account-costcenter IS NOT INITIAL AND
             ls_account-glaccount IS NOT INITIAL.

            MODIFY ENTITIES OF i_purchaserequisitiontp
              ENTITY purreqnitmaccountassignment
              UPDATE
              SET FIELDS WITH VALUE #(
                (
                  purchaserequisition =
                    lv_pr

                  purchaserequisitionitem =
                    lv_item

                  purchasereqnacctassgmtnumber =
                    ls_account-purchasereqnacctassgmtnumber

                  costcenter =
                    |{ ls_account-costcenter ALPHA = IN }|

                  glaccount =
                    |{ ls_account-glaccount ALPHA = IN }|
                )
              )
              FAILED lt_account_failed
              REPORTED lt_account_reported.

          ELSEIF ls_account-costcenter IS NOT INITIAL.

            MODIFY ENTITIES OF i_purchaserequisitiontp
              ENTITY purreqnitmaccountassignment
              UPDATE
              SET FIELDS WITH VALUE #(
                (
                  purchaserequisition =
                    lv_pr

                  purchaserequisitionitem =
                    lv_item

                  purchasereqnacctassgmtnumber =
                    ls_account-purchasereqnacctassgmtnumber

                  costcenter =
                    |{ ls_account-costcenter ALPHA = IN }|
                )
              )
              FAILED lt_account_failed
              REPORTED lt_account_reported.

          ELSEIF ls_account-glaccount IS NOT INITIAL.

            MODIFY ENTITIES OF i_purchaserequisitiontp
              ENTITY purreqnitmaccountassignment
              UPDATE
              SET FIELDS WITH VALUE #(
                (
                  purchaserequisition =
                    lv_pr

                  purchaserequisitionitem =
                    lv_item

                  purchasereqnacctassgmtnumber =
                    ls_account-purchasereqnacctassgmtnumber

                  glaccount =
                    |{ ls_account-glaccount ALPHA = IN }|
                )
              )
              FAILED lt_account_failed
              REPORTED lt_account_reported.

          ELSE.

            ev_success = abap_false.
            ev_message =
              |No CostCenter or GLAccount supplied for account assignment { ls_account-purchasereqnacctassgmtnumber }.|.
            RETURN.

          ENDIF.

        CATCH cx_root INTO DATA(lx_account_update).

          ev_success = abap_false.
          ev_message =
            |Account assignment update exception. PR={ lv_pr }, Item={ lv_item }.|.

          lv_message = lx_account_update->get_text( ).
          IF lv_message IS INITIAL.
            lv_message = lx_account_update->get_longtext( ).
          ENDIF.

          IF lv_message IS NOT INITIAL.
            ev_message =
              |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
          ENDIF.

          RETURN.

      ENDTRY.

      IF lt_account_failed IS NOT INITIAL.

        ev_success = abap_false.
        CLEAR ev_message.

        LOOP AT lt_account_reported-purreqnitmaccountassignment
             INTO DATA(ls_account_msg).

          IF ls_account_msg-%msg IS BOUND.
            lv_message = ls_account_msg-%msg->if_message~get_text( ).

            IF ev_message IS INITIAL.
              ev_message = lv_message.
            ELSE.
              ev_message =
                |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
            ENDIF.
          ENDIF.

        ENDLOOP.

        IF ev_message IS INITIAL.
          ev_message =
            |Account assignment update failed. PR={ lv_pr }, Item={ lv_item }.|.
        ENDIF.

        RETURN.

      ENDIF.

    ENDLOOP.

        "--------------------------------------------------------------
    " 5) UPDATE delivery address (if any)
    "--------------------------------------------------------------
    LOOP AT ls_pritem-_purreqnitmdeliveryaddress
         INTO DATA(ls_address).

      " Skip if AddressID is missing (cannot update without key)
*      IF ls_address-addressid IS INITIAL.
*        CONTINUE.
*      ENDIF.

      CLEAR:
        lt_address_failed,
        lt_address_reported.

      TRY.

          MODIFY ENTITIES OF i_purchaserequisitiontp
            ENTITY purreqnitmdeliveryaddress
            UPDATE
            SET FIELDS WITH VALUE #(
              (
                purchaserequisition     = lv_pr
                purchaserequisitionitem = lv_item
                " Removed: addressid - it's read-only and causes 500 error

                businesspartnername1    = ls_address-businesspartnername1
                businesspartnername2    = ls_address-businesspartnername2
              )
            )
            FAILED lt_address_failed
            REPORTED lt_address_reported.

        CATCH cx_root INTO DATA(lx_address_update).

          ev_success = abap_false.
          ev_message =
            |Delivery address update exception. PR={ lv_pr }, Item={ lv_item }.|.

          lv_message = lx_address_update->get_text( ).
          IF lv_message IS INITIAL.
            lv_message = lx_address_update->get_longtext( ).
          ENDIF.

          IF lv_message IS NOT INITIAL.
            ev_message =
              |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
          ENDIF.

          RETURN.

      ENDTRY.

      IF lt_address_failed IS NOT INITIAL.

        ev_success = abap_false.
        CLEAR ev_message.

        LOOP AT lt_address_reported-purreqnitmdeliveryaddress
             INTO DATA(ls_address_msg).

          IF ls_address_msg-%msg IS BOUND.
            lv_message = ls_address_msg-%msg->if_message~get_text( ).

            IF ev_message IS INITIAL.
              ev_message = lv_message.
            ELSE.
              ev_message =
                |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
            ENDIF.
          ENDIF.

        ENDLOOP.

        IF ev_message IS INITIAL.
          ev_message =
            |Delivery address update failed. PR={ lv_pr }, Item={ lv_item }.|.
        ENDIF.

        RETURN.

      ENDIF.

    ENDLOOP.

    "--------------------------------------------------------------
    " 6) COMMIT for this item
    "--------------------------------------------------------------
    TRY.

        COMMIT ENTITIES
          RESPONSE OF i_purchaserequisitiontp
          FAILED lt_commit_failed
          REPORTED lt_commit_reported.

      CATCH cx_root INTO DATA(lx_commit).

        ev_success = abap_false.
        ev_message = |Commit exception. PR={ lv_pr }, Item={ lv_item }.|.

        lv_message = lx_commit->get_text( ).
        IF lv_message IS INITIAL.
          lv_message = lx_commit->get_longtext( ).
        ENDIF.

        IF lv_message IS NOT INITIAL.
          ev_message =
            |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
        ENDIF.

        RETURN.

    ENDTRY.

    IF lt_commit_failed IS NOT INITIAL.

      ev_success = abap_false.
      CLEAR:
        ev_message,
        lt_all_messages.

      " Generic walk over EVERY component of REPORTED (root entity
      " purchaserequisitiontp + every child node: item, account
      " assignment, delivery address, text, etc.) so no message is
      " missed regardless of which node the framework attaches it to.
      lo_reported_descr ?= cl_abap_typedescr=>describe_by_data( lt_commit_reported ).

      LOOP AT lo_reported_descr->components INTO ls_reported_comp.

        UNASSIGN <lt_msg_tab>.

        ASSIGN COMPONENT ls_reported_comp-name
               OF STRUCTURE lt_commit_reported
               TO <lt_msg_tab>.

        IF sy-subrc <> 0 OR <lt_msg_tab> IS NOT ASSIGNED.
          CONTINUE.
        ENDIF.

        LOOP AT <lt_msg_tab> ASSIGNING <ls_msg_row>.

          UNASSIGN: <lv_msgid>, <lv_msgno>, <lv_msgty>,
                     <lv_msgv1>, <lv_msgv2>, <lv_msgv3>, <lv_msgv4>.

          ASSIGN COMPONENT '%MSGID' OF STRUCTURE <ls_msg_row> TO <lv_msgid>.
          ASSIGN COMPONENT '%MSGNO' OF STRUCTURE <ls_msg_row> TO <lv_msgno>.
          ASSIGN COMPONENT '%MSGTY' OF STRUCTURE <ls_msg_row> TO <lv_msgty>.
          ASSIGN COMPONENT '%MSGV1' OF STRUCTURE <ls_msg_row> TO <lv_msgv1>.
          ASSIGN COMPONENT '%MSGV2' OF STRUCTURE <ls_msg_row> TO <lv_msgv2>.
          ASSIGN COMPONENT '%MSGV3' OF STRUCTURE <ls_msg_row> TO <lv_msgv3>.
          ASSIGN COMPONENT '%MSGV4' OF STRUCTURE <ls_msg_row> TO <lv_msgv4>.

          IF <lv_msgid> IS NOT ASSIGNED OR <lv_msgno> IS NOT ASSIGNED
             OR <lv_msgty> IS NOT ASSIGNED.
            CONTINUE.
          ENDIF.

          CLEAR lv_message.

          MESSAGE ID <lv_msgid> TYPE <lv_msgty> NUMBER <lv_msgno>
            WITH <lv_msgv1> <lv_msgv2> <lv_msgv3> <lv_msgv4>
            INTO lv_message.

          IF lv_message IS NOT INITIAL.
            APPEND lv_message TO lt_all_messages.
          ENDIF.

        ENDLOOP.

      ENDLOOP.

      IF lt_all_messages IS NOT INITIAL.
        ev_message = |COMMIT ENTITIES failed. PR={ lv_pr }, Item={ lv_item }.|.
        LOOP AT lt_all_messages INTO lv_message.
          ev_message =
            |{ ev_message } { cl_abap_char_utilities=>newline }{ lv_message }|.
        ENDLOOP.
      ELSE.
        ev_message =
          |COMMIT ENTITIES failed with no message returned by the framework. { cl_abap_char_utilities=>newline }| &&
          |PR={ lv_pr }, Item={ lv_item }, AccountAssignmentCategory={ ls_pritem-accountassignmentcategory }. { cl_abap_char_utilities=>newline }| &&
          |If AccountAssignmentCategory is 'Q' (or any category requiring an account assignment) and no _PurchaseReqnAcctAssgmt node was supplied, this is the likely cause.|.
      ENDIF.

      RETURN.

    ENDIF.

    "--------------------------------------------------------------
    " 7) VERIFY this item
    "--------------------------------------------------------------
    CLEAR:
      lt_verify_failed,
      lt_verify_reported.

    TRY.

        READ ENTITIES OF i_purchaserequisitiontp
          ENTITY purchaserequisitionitem
          ALL FIELDS
          WITH VALUE #(
            (
              purchaserequisition     = lv_pr
              purchaserequisitionitem = lv_item
            )
          )
          RESULT DATA(lt_verify_result)
          FAILED lt_verify_failed
          REPORTED lt_verify_reported.

      CATCH cx_root INTO DATA(lx_verify).

        ev_success = abap_false.
        ev_message =
          |Update committed but verification read raised exception. PR={ lv_pr }, Item={ lv_item }.|.

        RETURN.

    ENDTRY.

    IF lt_verify_failed IS NOT INITIAL OR
       lt_verify_result IS INITIAL.

      ev_success = abap_false.
      ev_message =
        |Update committed but verification read failed. PR={ lv_pr }, Item={ lv_item }.|.

      RETURN.

    ENDIF.

    READ TABLE lt_verify_result
      INTO DATA(ls_verify_item)
      INDEX 1.

    IF sy-subrc <> 0.
      ev_success = abap_false.
      ev_message =
        |Update committed but verification item was not returned. PR={ lv_pr }, Item={ lv_item }.|.
      RETURN.
    ENDIF.

  ENDLOOP.

  " All items processed successfully
  ev_success = abap_true.
  ev_message =
    |All { lv_count } items updated successfully for PR { is_request-purchaserequisition }.|.

ENDMETHOD.
ENDCLASS.
