CLASS zcl_ce_operations_provider DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_rap_query_provider .
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_CE_OPERATIONS_PROVIDER IMPLEMENTATION.


  METHOD if_rap_query_provider~select.


    TRY.
        " 1. Check if data is requested by the Fiori/Key User App
        IF io_request->is_data_requested( ).

          " Get paging information (Offset and Page Size)
          DATA(lv_top)    = io_request->get_paging( )->get_page_size( ).
          DATA(lv_skip)   = io_request->get_paging( )->get_offset( ).

          " Get filter / search conditions passed from the Key User app
          DATA(lv_filter_cond) = io_request->get_filter( )->get_as_sql_string( ).

          DATA lt_business_data TYPE STANDARD TABLE OF zce_operation_CBO.

          " 2. Fetch data directly from your DB Table
          IF lv_filter_cond IS NOT INITIAL.
            SELECT material,
                   subcontracting_operation,
                   currency,
                   rate
              FROM zdt_operations
             WHERE (lv_filter_cond)
             ORDER BY material
              INTO TABLE @lt_business_data
              UP TO @lv_top ROWS OFFSET @lv_skip.
          ELSE.
            SELECT material,
                   subcontracting_operation,
                   currency,
                   rate
              FROM zdt_operations
             ORDER BY material
              INTO TABLE @lt_business_data
              UP TO @lv_top ROWS OFFSET @lv_skip.
          ENDIF.

          " 3. Set the response data for the Fiori App
          io_response->set_data( lt_business_data ).
        ENDIF.

        " 4. Set total record count if requested
        IF io_request->is_total_numb_of_rec_requested( ).
          SELECT COUNT( * ) FROM zdt_operations INTO @DATA(lv_total_count).
          io_response->set_total_number_of_records( lv_total_count ).
        ENDIF.

      CATCH cx_root.
        " Let the system handle the exception natively without generating custom types
    ENDTRY.

  ENDMETHOD.
ENDCLASS.
