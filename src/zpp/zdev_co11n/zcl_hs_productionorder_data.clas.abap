CLASS zcl_hs_productionorder_data DEFINITION PUBLIC CREATE PUBLIC .
  PUBLIC SECTION.
    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_HS_PRODUCTIONORDER_DATA IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    DATA: lv_request_method TYPE string,
          lv_request_body   TYPE string,
          lv_external_wc    TYPE c LENGTH 8.

    " 1. Define local structures matching your incoming UI5 JSON payload
    TYPES: BEGIN OF ty_payload,
             manufacturingorder         TYPE c LENGTH 12,
             orderinternalid            TYPE c LENGTH 12,
             orderoperationinternalid   TYPE c LENGTH 8,
             manufacturingorderoperation TYPE c LENGTH 4,
             productionplant            TYPE c LENGTH 4,
             workcenterinternalid       TYPE c LENGTH 8,
             mfgorderoperationtext      TYPE c LENGTH 40,
             workcenterstandardworkqty1 TYPE p LENGTH 7 DECIMALS 3,
             workcenterstandardworkqty2 TYPE p LENGTH 7 DECIMALS 3,
             workcenterstandardworkqty3 TYPE p LENGTH 7 DECIMALS 3,
             workcenterstandardworkqty4 TYPE p LENGTH 7 DECIMALS 3,
             workcenterstandardworkqty5 TYPE p LENGTH 7 DECIMALS 3,
             workcenterstandardworkqty6 TYPE p LENGTH 7 DECIMALS 3,
           END OF ty_payload.

    DATA: ls_payload TYPE ty_payload.

    " 2. Inspect the incoming request method
    lv_request_method = request->get_method( ).

    " Accept PATCH or PUT requests for processing updates
    IF lv_request_method <> 'PATCH' AND lv_request_method <> 'PUT'.
      response->set_status( i_code = 405 i_reason = 'Method Not Allowed' ).
      response->set_header_field( i_name = 'Content-Type' i_value = 'text/plain' ).
      response->set_text( 'Please use PATCH or PUT to update data.' ).
      RETURN.
    ENDIF.

    " 3. Read and parse the incoming JSON body from UI5
    lv_request_body = request->get_text( ).

    /ui2/cl_json=>deserialize( EXPORTING json = lv_request_body
                               CHANGING data = ls_payload ).

    " 4. Dynamic Master Data Translation Block
    " Fetch the external WorkCenter text name using the provided 8-digit technical ID and Plant
    SELECT SINGLE WorkCenter
      FROM i_workcenter
      WHERE WorkCenterInternalID = @ls_payload-workcenterinternalid
        AND Plant                = @ls_payload-productionplant
      INTO @lv_external_wc.

    IF sy-subrc <> 0.
      " If the lookup fails, gracefully reject with a descriptive error response
      response->set_status( i_code = 400 i_reason = 'Bad Request' ).
      response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      response->set_text( '{"status": "Error", "message": "Master Data Error: Internal Work Center ID '
                          && ls_payload-workcenterinternalid && ' does not exist in plant '
                          && ls_payload-productionplant && '."}' ).
      RETURN.
    ENDIF.

    " 5. Prepare data for the RAP transactional buffer via EML
    " Pass the resolved 'lv_external_wc' text string to the standard WorkCenter property
    MODIFY ENTITIES OF I_ProductionOrderTP
      ENTITY ProductionOrderOperation
        UPDATE FIELDS ( Plant
                        WorkCenter
                        OperationText
                        WorkCenterStandardWorkQty1
                        WorkCenterStandardWorkQty2
                        WorkCenterStandardWorkQty3
                        WorkCenterStandardWorkQty4
                        WorkCenterStandardWorkQty5
                        WorkCenterStandardWorkQty6 )
        WITH VALUE #( ( " RAP Keys
                        %key-OrderInternalID          = ls_payload-orderinternalid
                        %key-OrderOperationInternalID = ls_payload-orderoperationinternalid

                        " Data assignments
                        Plant                         = ls_payload-productionplant
                        WorkCenter                    = lv_external_wc " <-- Replaced with converted value
                        OperationText                 = ls_payload-mfgorderoperationtext
                        WorkCenterStandardWorkQty1    = ls_payload-workcenterstandardworkqty1
                        WorkCenterStandardWorkQty2    = ls_payload-workcenterstandardworkqty2
                        WorkCenterStandardWorkQty3    = ls_payload-workcenterstandardworkqty3
                        WorkCenterStandardWorkQty4    = ls_payload-workcenterstandardworkqty4
                        WorkCenterStandardWorkQty5    = ls_payload-workcenterstandardworkqty5
                        WorkCenterStandardWorkQty6    = ls_payload-workcenterstandardworkqty6

                        " Control flags to explicitly mark fields as changed
                        %control-Plant                      = if_abap_behv=>mk-on
                        %control-WorkCenter                 = if_abap_behv=>mk-on
                        %control-OperationText              = if_abap_behv=>mk-on
                        %control-WorkCenterStandardWorkQty1 = if_abap_behv=>mk-on
                        %control-WorkCenterStandardWorkQty2 = if_abap_behv=>mk-on
                        %control-WorkCenterStandardWorkQty3 = if_abap_behv=>mk-on
                        %control-WorkCenterStandardWorkQty4 = if_abap_behv=>mk-on
                        %control-WorkCenterStandardWorkQty5 = if_abap_behv=>mk-on
                        %control-WorkCenterStandardWorkQty6 = if_abap_behv=>mk-on ) )
      MAPPED DATA(ls_mapped)
      FAILED DATA(ls_failed)
      REPORTED DATA(ls_reported).

    " 6. Check if RAP processing encountered any transactional or business logic errors
    IF ls_failed IS NOT INITIAL.
      " Rollback transaction buffer if RAP validations failed
      ROLLBACK ENTITIES.

      DATA: lv_error_msg TYPE string.

      LOOP AT ls_reported-productionorderoperation INTO DATA(ls_rep) WHERE %msg IS BOUND.
        lv_error_msg = cl_message_helper=>get_text_for_message( ls_rep-%msg ).
        EXIT.
      ENDLOOP.

      " Fallback message if %msg wasn't populated but processing still failed
      IF lv_error_msg IS INITIAL.
        lv_error_msg = 'RAP validation update failed. Check order status or work center validity.'.
      ENDIF.

      response->set_status( i_code = 400 i_reason = 'Bad Request' ).
      response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
      response->set_text( '{"status": "Error", "message": "' && lv_error_msg && '"}' ).
      RETURN.
    ENDIF.

    " 7. Commit changes directly to the persistent database table
    COMMIT ENTITIES.

    " 8. Return success confirmation back to the frontend
    response->set_status( i_code = 200 i_reason = 'OK' ).
    response->set_header_field( i_name = 'Content-Type' i_value = 'application/json' ).
    response->set_text( '{"status": "Success", "message": "Work Center updated successfully."}' ).

  ENDMETHOD.
ENDCLASS.
