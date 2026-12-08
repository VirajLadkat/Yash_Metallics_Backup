CLASS zcl_ce_vehicleno_cbo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CE_VEHICLENO_CBO IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

   TRY.
        " 1. Check if data is requested by the Fiori/Key User App
        IF io_request->is_data_requested( ).

          " Get paging information (Offset and Page Size)
          DATA(lv_top)    = io_request->get_paging( )->get_page_size( ).
          DATA(lv_skip)   = io_request->get_paging( )->get_offset( ).

          " Get filter / search conditions passed from the Key User app
          DATA(lv_filter_cond) = io_request->get_filter( )->get_as_sql_string( ).

          DATA lt_business_data TYPE STANDARD TABLE OF zce_vehicle_No.

          " 2. Fetch data directly from your DB Table
          IF lv_filter_cond IS NOT INITIAL.
            SELECT Sr_No,
                  Vehicle_No
*                  transportername
              FROM zdt_vehiclenocbo
             WHERE (lv_filter_cond)
             ORDER BY Sr_No
              INTO TABLE @lt_business_data
              UP TO @lv_top ROWS OFFSET @lv_skip.
          ELSE.
            SELECT  Sr_No, "#EC CI_NOWHERE
                  Vehicle_No
*                  transportername
             FROM zdt_vehiclenocbo
             ORDER BY Sr_No
              INTO TABLE @lt_business_data
              UP TO @lv_top ROWS OFFSET @lv_skip.
          ENDIF.

          " 3. Set the response data for the Fiori App
          io_response->set_data( lt_business_data ).
        ENDIF.

        " 4. Set total record count if requested
        IF io_request->is_total_numb_of_rec_requested( ).
          SELECT COUNT( * ) FROM zdt_vehiclenocbo INTO @DATA(lv_total_count). "#EC CI_NOWHERE
          io_response->set_total_number_of_records( lv_total_count ).
        ENDIF.

     ##NO_HANDLER  CATCH cx_root.

        ENDTRY.


  ENDMETHOD.
ENDCLASS.
