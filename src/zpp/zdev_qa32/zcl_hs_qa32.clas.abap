CLASS zcl_hs_qa32 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_defectrecord,
             srno                 TYPE string,
             inspectionlot        TYPE string,
             material             TYPE string,
             plant                TYPE string,
             materialname         TYPE string,
             lotqty               TYPE string,
             defectcodegroup      TYPE string,
             defectcode           TYPE string,
             defectrecorddate     TYPE string,
             defectivequantity    TYPE string,
             chargehandname       TYPE string,
             defectcodename       TYPE string,
             corerejectiontype    TYPE string,
             corerejectiontypeqty TYPE string,
             castingdefectdate    TYPE string,
             supplierdefect       TYPE string,
             suppliernamedefect   TYPE string,
             defectremark         TYPE string,
           END OF ty_defectrecord.


    TYPES ty_t_defectrecord TYPE STANDARD TABLE OF ty_defectrecord WITH EMPTY KEY.

    TYPES: BEGIN OF ty_supplierrej,
             inspectionlot TYPE string,
             supplierno    TYPE string,
             materialno    TYPE string,
             rejectionqty  TYPE string,
             date1         TYPE string,
             plant1        TYPE string,
             supplerdefect TYPE string,
             defectmark    TYPE string,
           END OF ty_supplierrej.


    TYPES: BEGIN OF ty_status,
             inspectionlot TYPE string,
             defectrecord  TYPE string,
             resultrecord  TYPE string,
             usagedecision TYPE string,
           END OF ty_status.


    TYPES: BEGIN OF ty_usage,
             uiid                       TYPE string,
             srno                       TYPE string,
             inspectionlot              TYPE string,
             material                   TYPE string,
             plant                      TYPE string,
             materialname               TYPE string,
             lotqty                     TYPE string,
             unreststockstoragelocation TYPE string,
             udcode                     TYPE string,
             udcodevaluation            TYPE string,
             machiningrejection         TYPE string,
             castingrejection           TYPE string,
             customerrejection          TYPE string,
             foundryrejection           TYPE string,
             productiondate             TYPE string,
             remark                     TYPE string,
             reworkreturnstorelocation  TYPE string,
             scrapstock                 TYPE string,
             corerejection              TYPE string,
             reworkreturn               TYPE string,
             scrapstoragelocation       TYPE string,
             udcodegroup                TYPE string,
             tourestricteduse           TYPE string,
             udpostedby                 TYPE string,
             approvestatus              TYPE string,
           END OF ty_usage.

    TYPES: BEGIN OF ty_defecqtyud,
             uiid             TYPE string,
             srno             TYPE string,
             inspectionlot    TYPE string,
             defectqty        TYPE string,
             unrestrictedqty  TYPE string,
             scrapqty         TYPE string,
             reworkreturnqty  TYPE string,
             inspectionlotqty TYPE string,
           END OF ty_defecqtyud.

    TYPES: BEGIN OF ty_approval,
             inspectionlot            TYPE string,
             plant                    TYPE string,
             approvermailid           TYPE string,
             approvername             TYPE string,
             approverlevel            TYPE string,
             approverleveldescription TYPE string,
             status                   TYPE string,
             rejectionreason          TYPE string,
           END OF ty_approval.

    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS zcl_hs_qa32 IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_error_msg      TYPE string.

    response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
    response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

    TRY.
        DATA(lv_body) = request->get_text( ).
        DATA(lt_req) = request->get_form_fields( ).

        DATA(lv_type) = VALUE #( lt_req[ name = 'type' ]-value OPTIONAL ).

        DATA: ls_stat   TYPE ty_status,
              ls_status TYPE zdt_qa32status.


*===================================================
*                TABLE: ZDT_DEFC_REC
*===================================================
        IF lv_type = 'Defect'.
          DATA: ls_defrec TYPE ty_defectrecord.
          DATA: lt_defrec TYPE ty_t_defectrecord.
          DATA: ls_defectrecord TYPE zdt_defc_rec.
          DATA: lt_defectrecord TYPE STANDARD TABLE OF zdt_defc_rec WITH EMPTY KEY.
          DATA: lv_defqty TYPE decfloat34.

          CLEAR: ls_defrec, lt_defrec, ls_defectrecord, lt_defectrecord.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( lt_defrec ) ).

          IF lt_defrec IS INITIAL.
            response->set_status( i_code = 400 ).
            response->set_text( 'No defect records received' ).
            RETURN.
          ENDIF.

          "-------------------------------
          " Validate ALL rows first (nothing is written if any row fails)
          "-------------------------------
          LOOP AT lt_defrec INTO ls_defrec.
            IF ls_defrec-inspectionlot IS INITIAL.
              response->set_status( i_code = 400 ).
              response->set_text( |Row { sy-tabix }: Inspection Lot is mandatory| ).
              RETURN.
            ENDIF.

            CLEAR lv_defqty.
            TRY.
                lv_defqty = ls_defrec-defectivequantity.
              CATCH cx_sy_conversion_error.
                lv_defqty = 0.
            ENDTRY.

            IF lv_defqty <= 0.
              response->set_status( i_code = 400 ).
              response->set_text( |Row { sy-tabix }: Defective Quantity is mandatory and must be greater than 0| ).
              RETURN.
            ENDIF.
          ENDLOOP.

          "-------------------------------
          " Build rows with sequential Srno
          "-------------------------------
          SELECT SINGLE MAX( srno ) FROM zdt_defc_rec INTO @DATA(lv_srno). "#EC CI_NOWHERE

          LOOP AT lt_defrec INTO ls_defrec.
            lv_srno += 1.

            CLEAR ls_defectrecord.
            ls_defectrecord-client                  = sy-mandt.
            ls_defectrecord-srno                    = lv_srno.
            ls_defectrecord-inspectionlot           = ls_defrec-inspectionlot.
            ls_defectrecord-material                = ls_defrec-material.
            ls_defectrecord-plant                   = ls_defrec-plant.
            ls_defectrecord-materialname            = ls_defrec-materialname.
            ls_defectrecord-lotqty                  = ls_defrec-lotqty.
            ls_defectrecord-defectcodegroup         = ls_defrec-defectcodegroup.
            ls_defectrecord-defectcode              = ls_defrec-defectcode.
            ls_defectrecord-defectrecorddate        = ls_defrec-defectrecorddate.
            ls_defectrecord-defectivequantity       = ls_defrec-defectivequantity.
            ls_defectrecord-chargehandname          = ls_defrec-chargehandname.
            ls_defectrecord-defectcodename          = ls_defrec-defectcodename.
            ls_defectrecord-corerejectiontype       = ls_defrec-corerejectiontype.
            ls_defectrecord-corerejectiontypeqty    = ls_defrec-corerejectiontypeqty.
            ls_defectrecord-castingdefectdate       = ls_defrec-castingdefectdate.
            ls_defectrecord-supplierdefect          = ls_defrec-supplierdefect.
            ls_defectrecord-suppliernamedefect      = ls_defrec-suppliernamedefect.
            ls_defectrecord-defectremark            = ls_defrec-defectremark.
            ls_defectrecord-createdby               = sy-uname.
            GET TIME STAMP FIELD ls_defectrecord-createdat.
            APPEND ls_defectrecord TO lt_defectrecord.
          ENDLOOP.

          "-------------------------------
          " Update Status Table (once per request)
          "-------------------------------
          CLEAR ls_status.

          ls_status-client         = sy-mandt.
          ls_status-inspectionlot  = lt_defrec[ 1 ]-inspectionlot.
          ls_status-defectrecord   = 'X'.
          ls_status-createdby      = sy-uname.
          GET TIME STAMP FIELD ls_status-createdat.

          MODIFY zdt_qa32status FROM @ls_status.
          IF sy-subrc <> 0.
            ROLLBACK WORK.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save Status Table' ).
            RETURN.
          ENDIF.

          "-------------------------------
          " Save all Defect Records in one go
          "-------------------------------
          INSERT zdt_defc_rec FROM TABLE @lt_defectrecord.
          IF sy-subrc <> 0.
            ROLLBACK WORK.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to Defect Record Table' ).
            RETURN.
          ENDIF.






*===================================================
*                TABLE: ZDT_Approval
*===================================================
        ELSEIF lv_type = 'Approval'.

          DATA: ls_approval        TYPE ty_approval,
                ls_approvalrecords TYPE zdt_approval,
                ls_existingapp     TYPE zdt_approval.

          CLEAR: ls_approval, ls_approvalrecords, ls_existingapp.

          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_approval ) ).

          "---------------------------------------
          " Check if Approval record already exists
          "---------------------------------------
          SELECT SINGLE *
            FROM zdt_approval
            WHERE inspectionlot = @ls_approval-inspectionlot
              AND plant         = @ls_approval-plant
            INTO @ls_existingapp.             "#EC CI_ALL_FIELDS_NEEDED

          IF sy-subrc = 0.

            UPDATE zdt_approval
              SET approvermailid           = @ls_approval-approvermailid,
                  approvername             = @ls_approval-approvername,
                  approverlevel            = @ls_approval-approverlevel,
                  approverleveldescription = @ls_approval-approverleveldescription,
                  status                   = @ls_approval-status,
                  rejectionreason          = @ls_approval-rejectionreason
              WHERE inspectionlot = @ls_approval-inspectionlot
                AND plant         = @ls_approval-plant.

            IF sy-subrc <> 0.
              response->set_status( i_code = 400 ).
              response->set_text( 'Failed to update Approval record' ).
              RETURN.
            ENDIF.

          ELSE.

            "New record
            ls_approvalrecords-client                   = sy-mandt.
            ls_approvalrecords-inspectionlot            = ls_approval-inspectionlot.
            ls_approvalrecords-plant                    = ls_approval-plant.
            ls_approvalrecords-approvermailid           = ls_approval-approvermailid.
            ls_approvalrecords-approvername             = ls_approval-approvername.
            ls_approvalrecords-approverlevel            = ls_approval-approverlevel.
            ls_approvalrecords-approverleveldescription = ls_approval-approverleveldescription.
            ls_approvalrecords-status                   = ls_approval-status.
            ls_approvalrecords-rejectionreason          = ls_approval-rejectionreason.
            ls_approvalrecords-createdby                = sy-uname.
            GET TIME STAMP FIELD ls_approvalrecords-createdat.

            INSERT zdt_approval FROM @ls_approvalrecords.

            IF sy-subrc <> 0.
              response->set_status( i_code = 400 ).
              response->set_text( 'Failed to save Approval record' ).
              RETURN.
            ENDIF.

          ENDIF.







*===================================================
*                TABLE: ZDT_USAGE_DEC For Approval
*===================================================
        ELSEIF lv_type = 'UsageApproval'.

          DATA: ls_usdecapproval    TYPE ty_usage,
                ls_usagedecapproval TYPE zdt_usage_dec,
                ls_existinguapp     TYPE zdt_usage_dec.

          CLEAR: ls_usdecapproval, ls_usagedecapproval.

          DATA(lv_uuid1) = cl_system_uuid=>create_uuid_x16_static( ).

          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_usdecapproval ) ).

          "Check if record already exists
          SELECT SINGLE *
            FROM zdt_usage_dec
            WHERE inspectionlot = @ls_usdecapproval-inspectionlot
              AND plant         = @ls_usdecapproval-plant
            INTO @ls_existinguapp.

          IF sy-subrc = 0.

            "Record exists -> Update only Approval Status
            ls_existinguapp-approvestatus = ls_usdecapproval-approvestatus.

            MODIFY zdt_usage_dec FROM @ls_existinguapp.

            IF sy-subrc <> 0.
              response->set_status( i_code = 400 ).
              response->set_text( 'Failed to update Approval Status' ).
              RETURN.
            ENDIF.

          ELSE.

            "Record doesn't exist -> Insert new record
            ls_usagedecapproval-client                     = sy-mandt.
            ls_usagedecapproval-srno                       = ls_usdecapproval-srno.
            ls_usagedecapproval-uiid                       = lv_uuid1.
            ls_usagedecapproval-inspectionlot              = ls_usdecapproval-inspectionlot.
            ls_usagedecapproval-material                   = ls_usdecapproval-material.
            ls_usagedecapproval-plant                      = ls_usdecapproval-plant.
            ls_usagedecapproval-materialname               = ls_usdecapproval-materialname.
            ls_usagedecapproval-lotqty                     = ls_usdecapproval-lotqty.
            ls_usagedecapproval-unreststockstoragelocation = ls_usdecapproval-unreststockstoragelocation.
            ls_usagedecapproval-udcode                     = ls_usdecapproval-udcode.
            ls_usagedecapproval-udcodevaluation            = ls_usdecapproval-udcodevaluation.
            ls_usagedecapproval-machiningrejection         = ls_usdecapproval-machiningrejection.
            ls_usagedecapproval-castingrejection           = ls_usdecapproval-castingrejection.
            ls_usagedecapproval-customerrejection          = ls_usdecapproval-customerrejection.
            ls_usagedecapproval-foundryrejection           = ls_usdecapproval-foundryrejection.
            ls_usagedecapproval-productiondate             = ls_usdecapproval-productiondate.
            ls_usagedecapproval-remark                     = ls_usdecapproval-remark.
            ls_usagedecapproval-reworkreturnstorelocation  = ls_usdecapproval-reworkreturnstorelocation.
            ls_usagedecapproval-scrapstock                 = ls_usdecapproval-scrapstock.
            ls_usagedecapproval-corerejection              = ls_usdecapproval-corerejection.
            ls_usagedecapproval-reworkreturn               = ls_usdecapproval-reworkreturn.
            ls_usagedecapproval-scrapstoragelocation       = ls_usdecapproval-scrapstoragelocation.
            ls_usagedecapproval-udcodegroup                = ls_usdecapproval-udcodegroup.
            ls_usagedecapproval-tourestricteduse           = ls_usdecapproval-tourestricteduse.
            ls_usagedecapproval-udpostedby                 = ls_usdecapproval-udpostedby.
            ls_usagedecapproval-approvestatus              = ls_usdecapproval-approvestatus.
            ls_usagedecapproval-createdby                  = sy-uname.

            GET TIME STAMP FIELD ls_usagedecapproval-createdat.

            INSERT zdt_usage_dec FROM @ls_usagedecapproval.

            IF sy-subrc <> 0.
              response->set_status( i_code = 400 ).
              response->set_text( 'Failed to save to Usage Decision' ).
              RETURN.
            ENDIF.

          ENDIF.







*===================================================
*                TABLE: ZDT_USAGE_DEC
*===================================================
        ELSEIF lv_type = 'Usage'.
          DATA: ls_usdec TYPE ty_usage.
          DATA: ls_usagedec TYPE zdt_usage_dec.
          DATA: ls_existing TYPE zdt_usage_dec.
          CLEAR ls_usdec.
          DATA(lv_uuid) = cl_system_uuid=>create_uuid_x16_static( ).

          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_usdec ) ).
          ls_usagedec-client                          = sy-mandt.
          ls_usagedec-srno                            = ls_usdec-srno.
          ls_usagedec-uiid                            = lv_uuid.
          ls_usagedec-inspectionlot                   = ls_usdec-inspectionlot.
          ls_usagedec-material                        = ls_usdec-material.
          ls_usagedec-plant                           = ls_usdec-plant.
          ls_usagedec-materialname                    = ls_usdec-materialname.
          ls_usagedec-lotqty                          = ls_usdec-lotqty.
          ls_usagedec-unreststockstoragelocation      = ls_usdec-unreststockstoragelocation.
          ls_usagedec-udcode                          = ls_usdec-udcode.
          ls_usagedec-udcodevaluation                 = ls_usdec-udcodevaluation.
          ls_usagedec-machiningrejection              = ls_usdec-machiningrejection.
          ls_usagedec-castingrejection                = ls_usdec-castingrejection.
          ls_usagedec-customerrejection               = ls_usdec-customerrejection.
          ls_usagedec-foundryrejection                = ls_usdec-foundryrejection.
          ls_usagedec-productiondate                  = ls_usdec-productiondate.
          ls_usagedec-remark                          = ls_usdec-remark.
          ls_usagedec-reworkreturnstorelocation       = ls_usdec-reworkreturnstorelocation.
          ls_usagedec-scrapstock                      = ls_usdec-scrapstock.
          ls_usagedec-corerejection                   = ls_usdec-corerejection.
          ls_usagedec-reworkreturn                    = ls_usdec-reworkreturn.
          ls_usagedec-scrapstoragelocation            = ls_usdec-scrapstoragelocation.
          ls_usagedec-udcodegroup                     = ls_usdec-udcodegroup.
          ls_usagedec-tourestricteduse                = ls_usdec-tourestricteduse.
          ls_usagedec-udpostedby                      = ls_usdec-udpostedby.
          ls_usagedec-approvestatus                   = ls_usdec-approvestatus.
          ls_usagedec-createdby                       = sy-uname.
          GET TIME STAMP FIELD ls_usagedec-createdat.


          "-------------------------------
          " Update existing record if available
          "-------------------------------
          SELECT SINGLE *
          FROM zdt_usage_dec
          WHERE inspectionlot = @ls_usdec-inspectionlot
          INTO CORRESPONDING FIELDS OF @ls_existing.

          IF sy-subrc = 0.

            ls_usagedec-uiid = ls_existing-uiid.

            ls_usagedec-machiningrejection =
              ls_existing-machiningrejection + ls_usdec-machiningrejection.

            ls_usagedec-castingrejection =
              ls_existing-castingrejection + ls_usdec-castingrejection.

            ls_usagedec-customerrejection =
              ls_existing-customerrejection + ls_usdec-customerrejection.

            ls_usagedec-foundryrejection =
              ls_existing-foundryrejection + ls_usdec-foundryrejection.

            ls_usagedec-scrapstock =
              ls_existing-scrapstock + ls_usdec-scrapstock.

            ls_usagedec-corerejection =
              ls_existing-corerejection + ls_usdec-corerejection.

            ls_usagedec-reworkreturn =
              ls_existing-reworkreturn + ls_usdec-reworkreturn.

            ls_usagedec-tourestricteduse =
              ls_existing-tourestricteduse + ls_usdec-tourestricteduse.

            "Overwrite latest values
            ls_usagedec-productiondate = ls_usdec-productiondate.
            ls_usagedec-remark         = ls_usdec-remark.
            ls_usagedec-approvestatus  = ls_usdec-approvestatus.

            "Keep original creation details
            ls_usagedec-udpostedby = ls_existing-udpostedby.
            ls_usagedec-createdby = ls_existing-createdby.
            ls_usagedec-createdat = ls_existing-createdat.

          ENDIF.

          "-------------------------------
          " Update Status Table
          "-------------------------------
          CLEAR ls_status.

          ls_status-client         = sy-mandt.
          ls_status-inspectionlot  = ls_defrec-inspectionlot.
          ls_status-usagedecision   = 'X'.
          ls_status-createdby      = sy-uname.
          GET TIME STAMP FIELD ls_status-createdat.

          MODIFY zdt_qa32status FROM @ls_status.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save Usage Decision Status Table' ).
            RETURN.
          ENDIF.

          "-------------------------------
          " Save Usage Decision
          "-------------------------------
          MODIFY zdt_usage_dec FROM @ls_usagedec.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to Usage Decision' ).
            RETURN.
          ENDIF.








*===================================================
*                TABLE: ZDT_QA32_SR
*===================================================
        ELSEIF lv_type = 'Supplier'.

          DATA: ls_supprej TYPE ty_supplierrej.
          DATA: ls_supplierrej TYPE zdt_qa32_sr.
          CLEAR ls_supprej.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_supprej ) ).

*        IF ls_supprej-inspectionlot IS NOT INITIAL.
          ls_supplierrej-client               = sy-mandt.
          ls_supplierrej-inspectionlot        = ls_supprej-inspectionlot.
          ls_supplierrej-supplierno           = ls_supprej-supplierno.
          ls_supplierrej-materialno           = ls_supprej-materialno.
          ls_supplierrej-rejectionqty         = ls_supprej-rejectionqty.
          ls_supplierrej-date1                = ls_supprej-date1.
          ls_supplierrej-plant1               = ls_supprej-plant1.
          ls_supplierrej-supplierdefect       = ls_supprej-supplerdefect.
          ls_supplierrej-defectremark         = ls_supprej-defectmark.
          ls_supplierrej-createdby            = sy-uname.
          GET TIME STAMP FIELD ls_supplierrej-createdat.

          MODIFY zdt_qa32_sr FROM @ls_supplierrej.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to Supplier Rejection Table' ).
            RETURN.
          ENDIF.







*===================================================
*                TABLE: ZDT_QA32STATUS
*===================================================
        ELSEIF lv_type = 'Result'.

          DATA: ls_resstat TYPE ty_status.
          DATA: ls_resultstatus TYPE zdt_qa32status.

          CLEAR: ls_resstat, ls_resultstatus.
          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_resstat ) ).

          ls_resultstatus-client                  = sy-mandt.
          ls_resultstatus-inspectionlot                    = ls_resstat-inspectionlot.
          ls_resultstatus-resultrecord           = 'X'.
          ls_resultstatus-createdby               = sy-uname.
          GET TIME STAMP FIELD ls_resultstatus-createdat.

          MODIFY zdt_qa32status FROM @ls_resultstatus.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save Result ' ).
            RETURN.
          ENDIF.




*===================================================
*                TABLE: ZDT_DEFECQTYUD
*===================================================
        ELSEIF lv_type = 'DefectQtyUD'.
          DATA: ls_defecqty   TYPE ty_defecqtyud,
                ls_defecqtyud TYPE zdt_defecqtyud,
                ls_exist      TYPE zdt_defecqtyud.

          CLEAR: ls_defecqty, ls_defecqtyud, ls_exist.

          xco_cp_json=>data->from_string( lv_body )->write_to( REF #( ls_defecqty ) ).

          SELECT SINGLE *
            FROM zdt_defecqtyud
            WHERE inspectionlot = @ls_defecqty-inspectionlot
            INTO @ls_exist.

          IF sy-subrc = 0.
            ls_defecqtyud-client           = sy-mandt.
            ls_defecqtyud-srno             = ls_exist-srno.
            ls_defecqtyud-inspectionlot    = ls_defecqty-inspectionlot.
            ls_defecqtyud-defectqty        = ls_exist-defectqty        + ls_defecqty-defectqty.
            ls_defecqtyud-unrestrictedqty  = ls_exist-unrestrictedqty  + ls_defecqty-unrestrictedqty.
            ls_defecqtyud-scrapqty         = ls_exist-scrapqty         + ls_defecqty-scrapqty.
            ls_defecqtyud-reworkreturnqty  = ls_exist-reworkreturnqty  + ls_defecqty-reworkreturnqty.
            ls_defecqtyud-inspectionlotqty = ls_exist-inspectionlotqty + ls_defecqty-inspectionlotqty.
            ls_defecqtyud-createdby        = ls_exist-createdby.
            ls_defecqtyud-createdat        = ls_exist-createdat.
          ELSE.
            SELECT SINGLE MAX( srno )
              FROM zdt_defecqtyud
              INTO @DATA(lv_srnodefecud).               "#EC CI_NOWHERE

            IF lv_srnodefecud IS INITIAL.
              lv_srnodefecud = 1.
            ELSE.
              lv_srnodefecud += 1.
            ENDIF.

            ls_defecqtyud-client           = sy-mandt.
            ls_defecqtyud-srno             = lv_srnodefecud.
            ls_defecqtyud-inspectionlot    = ls_defecqty-inspectionlot.
            ls_defecqtyud-defectqty        = ls_defecqty-defectqty.
            ls_defecqtyud-unrestrictedqty  = ls_defecqty-unrestrictedqty.
            ls_defecqtyud-scrapqty         = ls_defecqty-scrapqty.
            ls_defecqtyud-reworkreturnqty  = ls_defecqty-reworkreturnqty.
            ls_defecqtyud-inspectionlotqty = ls_defecqty-inspectionlotqty.
            ls_defecqtyud-createdby        = sy-uname.
            GET TIME STAMP FIELD ls_defecqtyud-createdat.
          ENDIF.

          MODIFY zdt_defecqtyud FROM @ls_defecqtyud.
          IF sy-subrc <> 0.
            response->set_status( i_code = 400 ).
            response->set_text( 'Failed to save to Usage Decision' ).
            RETURN.
          ENDIF.



          COMMIT WORK.
          response->set_status( i_code = 201 ).
          response->set_text( |'Inspection Lot Created Successfully' { ls_defrec-materialname }| ).
        ENDIF.

      CATCH cx_root INTO DATA(lx_error).
        ROLLBACK WORK.
        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
