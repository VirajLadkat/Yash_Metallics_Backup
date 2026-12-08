*CLASS zcl_productionplanchange DEFINITION
*  PUBLIC
*  CREATE PUBLIC .
*
*  PUBLIC SECTION.
*    " Structure to hold the deserialized JSON payload from the incoming HTTP request.
*    " The JSON body is expected to contain a single field: plannedquantity.
*    TYPES: BEGIN OF ty_planchange,
*             plannedquantity TYPE string,
*           END OF ty_planchange.
*
*    " Implements the standard HTTP service extension interface so this class
*    " can act as the handler for an exposed HTTP service endpoint.
*    INTERFACES if_http_service_extension .
*  PROTECTED SECTION.
*  PRIVATE SECTION.
*    "====================================================================
*    " Method: convert_period_to_label
*    " Purpose: Converts period date format from YYYYMMDD to readable DD.MM.YYYY
*    " Example: 20240115 becomes 15.01.2024
*    " Parameters:
*    "   - iv_period:   Input period in YYYYMMDD format
*    " Returns:
*    "   - rv_label:    Formatted period as DD.MM.YYYY
*    "====================================================================
*    " Private helper used only internally to make error messages more readable
*    " (used when reporting which period an item-level error belongs to).
*    METHODS convert_period_to_label IMPORTING iv_period       TYPE string
*                                    RETURNING VALUE(rv_label) TYPE string.
*ENDCLASS.
*
*
*
*CLASS ZCL_PRODUCTIONPLANCHANGE IMPLEMENTATION.
*
*
*  METHOD if_http_service_extension~handle_request.
*    " Local variable to accumulate error message text (built up across multiple
*    " loops if there are several header/item errors to report back to the caller).
*    DATA: lv_error_msg     TYPE string,
*          " Declared but not used in the current logic (legacy/unused variable).
*          lv_pir_number    TYPE string,
*          " Temporary holder for a single extracted message's text.
*          lv_msg_text      TYPE string,
*          " Declared but not used in the current logic (legacy/unused variable).
*          lv_formatted_msg TYPE string,
*          " Work area representing one row of the custom daily-plan table (zdt_dailyplan)
*          " that will be updated with the new planned quantity for the relevant day.
*          ls_dailyplan     TYPE zdt_dailyplan.
*
*    " Holds the current timestamp, used to stamp the daily plan row with last-changed info.
*    DATA: lv_timestamp TYPE timestampl.
*    TRY.
*        " Getting the Fields sent at the URL
*        " Reads all URL/form fields (query parameters) sent with the HTTP request,
*        " e.g. ?product=...&plant=...&mrparea=...
*        DATA(req) = request->get_form_fields(  ).
*        " Getting the Payload sent at the POST call
*        " Reads the raw text body of the POST request (expected to be JSON).
*        DATA(req_payload) = request->get_text(  ).
*
*        " Extract each expected query parameter individually from the form fields table.
*        " VALUE #( ... OPTIONAL ) safely defaults to an empty string if the field is missing,
*        " avoiding a runtime exception if any parameter wasn't passed.
*        DATA(lv_product)              = VALUE #( req[ name = 'product'              ]-value OPTIONAL ).
*        DATA(lv_plant)                = VALUE #( req[ name = 'plant'                ]-value OPTIONAL ).
*        DATA(lv_mrparea)              = VALUE #( req[ name = 'mrparea'              ]-value OPTIONAL ).
*        DATA(lv_plndindeprqmttype)    = VALUE #( req[ name = 'plndindeprqmttype'    ]-value OPTIONAL ).
*        DATA(lv_plndindeprqmtversion) = VALUE #( req[ name = 'plndindeprqmtversion' ]-value OPTIONAL ).
*        DATA(lv_requirementplan)      = VALUE #( req[ name = 'requirementplan'      ]-value OPTIONAL ).
*        DATA(lv_requirementsegment)   = VALUE #( req[ name = 'requirementsegment'   ]-value OPTIONAL ).
*        DATA(lv_plndindeprqmtperiod)  = VALUE #( req[ name = 'plndindeprqmtperiod'  ]-value OPTIONAL ).
*        DATA(lv_periodtype)           = VALUE #( req[ name = 'periodtype'           ]-value OPTIONAL ).
*
*        " Work area that will hold the deserialized JSON payload (the new planned quantity).
*        DATA ls_planchange TYPE ty_planchange.
*        " Transfer JSON Data to the WorkArea
*        " Uses XCO API (SAP's modern XML/JSON processing library)
*        " Deserializes the JSON payload into the ABAP structure
*        " Parses req_payload (raw JSON string) and maps its fields onto ls_planchange
*        " (i.e. populates ls_planchange-plannedquantity from the JSON body).
*        xco_cp_json=>data->from_string( req_payload )->write_to( REF #( ls_planchange ) ).
*
*        " Set CORS header to allow requests from any origin (*)
*        " Enables cross-origin requests so this endpoint can be called from web apps
*        " hosted on any domain (e.g. a separate front-end UI).
*        response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
*
*        " Allow credentials (cookies, authentication) in cross-origin requests
*        " Note: combining this with Allow-Origin '*' is unusual/restricted by browsers,
*        " but is set here to permit credentialed cross-origin calls.
*        response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
*
*        " Use RAP (RESTful ABAP Programming) MODIFY ENTITIES to update the planned
*        " independent requirement item (PIR) in the standard business object,
*        " based on the key fields extracted from the request and the new quantity
*        " from the JSON payload.
*        MODIFY ENTITIES OF i_plndindeprqmttp
*         ENTITY plannedindependentrqmtitem
*         UPDATE FROM VALUE #( (
*         product = lv_product
*         plant = lv_plant
*         mrparea = lv_mrparea
*         plndindeprqmtversion = lv_plndindeprqmtversion
*         plndindeprqmttype = lv_plndindeprqmttype
*         requirementplan = lv_requirementplan
*         requirementsegment = lv_requirementsegment
*         plndindeprqmtperiod = lv_plndindeprqmtperiod
*         periodtype = lv_periodtype
*         plannedquantity = ls_planchange-plannedquantity
*         %control-plannedquantity = 1   " Marks plannedquantity as the field to actually update
*         ) )
*         MAPPED DATA(ls_mapped)     " Keys/values successfully mapped by the framework
*         FAILED DATA(ls_failed)     " Entries that failed during the MODIFY (validation, locks, etc.)
*         REPORTED DATA(ls_reported). " Messages (errors/warnings) generated during MODIFY
*
*        " Only proceed to COMMIT if the in-memory MODIFY ENTITIES step had no failures.
*        IF ls_failed IS INITIAL.
*          " Persist the buffered changes from MODIFY ENTITIES to the database.
*          COMMIT ENTITIES
*           RESPONSE OF i_plndindeprqmttp
*           FAILED DATA(ls_save_failed)     " Entries that failed during the actual save/commit
*           REPORTED DATA(ls_save_reported). " Messages generated during the commit phase
*
*          " Only continue with the custom daily-plan table update if the commit succeeded.
*          IF ls_save_failed IS INITIAL.
*
*            " Read the most relevant daily-plan header/detail rows for the given
*            " material (product) and plant, joining the header table (zdt_pp_zmd61)
*            " with the daily detail table (zdt_dailyplan) that stores per-day quantities
*            " (day1 ... day31) for a given month/year version.
*            SELECT a~headerid,
*                   a~serialno1 AS srno,
*                   a~plant1,
*                   a~materialcode1,
*                   a~materialdescription1,
*                   b~childid,
*                   b~serialno1,
*                   b~versionactive1,
*                   b~uom1,
*                   b~updatedversion1,
*                   b~updatedversiondate1,
*                   b~month1,
*                   b~year1,
*                   b~day1,
*                   b~day2,
*                   b~day3,
*                   b~day4,
*                   b~day5,
*                   b~day6,
*                   b~day7,
*                   b~day8,
*                   b~day9,
*                   b~day10,
*                   b~day11,
*                   b~day12,
*                   b~day13,
*                   b~day14,
*                   b~day15,
*                   b~day16,
*                   b~day17,
*                   b~day18,
*                   b~day19,
*                   b~day20,
*                   b~day21,
*                   b~day22,
*                   b~day23,
*                   b~day24,
*                   b~day25,
*                   b~day26,
*                   b~day27,
*                   b~day28,
*                   b~day29,
*                   b~day30,
*                   b~day31,
*                   b~createdat,
*                   b~createdby,
*                   b~lastchangedby,
*                   b~lastchangedat
*              FROM zdt_pp_zmd61 AS a
*              INNER JOIN zdt_dailyplan AS b
*                ON b~headerid = a~headerid
*              WHERE a~materialcode1 = @lv_product
*                AND a~plant1        = @lv_plant
*              INTO TABLE @DATA(lt_daily).
*
*            " Sort the result so the most recently created/changed row is first,
*            " ensuring we update the latest active version of the daily plan.
*            SORT lt_daily BY createdat DESCENDING lastchangedat DESCENDING.
*            " Take the top (most recent) row as the daily-plan record to update.
*            ls_dailyplan = CORRESPONDING #( lt_daily[ 1 ] ).
*
*            " Capture current timestamp and the technical user name executing this
*            " request, to stamp the record with "last changed" audit information.
*            GET TIME STAMP FIELD lv_timestamp.
*            DATA(lv_user)       = cl_abap_context_info=>get_user_technical_name( ).
*            " Only attempt to update day fields if a matching daily-plan row was found.
*            IF ls_dailyplan IS NOT INITIAL.
*              DATA(lv_date)    = CONV d( lv_plndindeprqmtperiod ).
*
*              cl_scal_utils=>date_compute_day(
*                  EXPORTING
*                    iv_date       = lv_date " Format: YYYYMMDD
*                  IMPORTING
*                    ev_weekday_number = DATA(lv_day_num1)  " Returns a number from 1 to 7
*                    ev_weekday_name   = DATA(lv_day_text) " Returns the name (e.g., 'SUNDAY')
*                ).
*
*              IF lv_day_num1 = 1.
*                lv_date -= 1.
*              ENDIF.
*
*              SELECT SINGLE plndindeprqmtinternalid,
*                     product,
*                     plant,
*                     plndindeprqmtversion,
*                     plndindeprqmttype,
*                     plndindeprqmtperiod,
*                     plndindeprqmtisactive,
*                     requirementplan,
*                     requirementsegment,
*                     productname,
*                     periodtype,
*                     baseunit,
*                     plannedquantity
*              FROM zi_planneddetails
*              WHERE product              = @lv_product
*                AND plant                = @lv_plant
*                AND plndindeprqmttype    = @lv_plndindeprqmttype
*                AND plndindeprqmtversion = @lv_plndindeprqmtversion
*                AND plndindeprqmtperiod  = @lv_date
*              INTO @DATA(ls_dailyplanning).
*
*
*              " Extract the day-of-month portion (positions 7-8) from the YYYYMMDD
*              " period string to know which day1..day31 field to update.
*              DATA(lv_day_num) = ls_dailyplanning-plndindeprqmtperiod+6(2).
*              " New quantity value coming from the parsed JSON payload.
**              DATA(lv_qty)     = ls_planchange-plannedquantity.
*
*
*
*              " Map the numeric day-of-month onto the corresponding dayXX field
*              " in the daily-plan structure and assign the new quantity to it.
*              CASE lv_day_num.
*                WHEN 1.  ls_dailyplan-day1  = ls_dailyplanning-PlannedQuantity.
*                WHEN 2.  ls_dailyplan-day2  = ls_dailyplanning-PlannedQuantity.
*                WHEN 3.  ls_dailyplan-day3  = ls_dailyplanning-PlannedQuantity.
*                WHEN 4.  ls_dailyplan-day4  = ls_dailyplanning-PlannedQuantity.
*                WHEN 5.  ls_dailyplan-day5  = ls_dailyplanning-PlannedQuantity.
*                WHEN 6.  ls_dailyplan-day6  = ls_dailyplanning-PlannedQuantity.
*                WHEN 7.  ls_dailyplan-day7  = ls_dailyplanning-PlannedQuantity.
*                WHEN 8.  ls_dailyplan-day8  = ls_dailyplanning-PlannedQuantity.
*                WHEN 9.  ls_dailyplan-day9  = ls_dailyplanning-PlannedQuantity.
*                WHEN 10. ls_dailyplan-day10 = ls_dailyplanning-PlannedQuantity.
*                WHEN 11. ls_dailyplan-day11 = ls_dailyplanning-PlannedQuantity.
*                WHEN 12. ls_dailyplan-day12 = ls_dailyplanning-PlannedQuantity.
*                WHEN 13. ls_dailyplan-day13 = ls_dailyplanning-PlannedQuantity.
*                WHEN 14. ls_dailyplan-day14 = ls_dailyplanning-PlannedQuantity.
*                WHEN 15. ls_dailyplan-day15 = ls_dailyplanning-PlannedQuantity.
*                WHEN 16. ls_dailyplan-day16 = ls_dailyplanning-PlannedQuantity.
*                WHEN 17. ls_dailyplan-day17 = ls_dailyplanning-PlannedQuantity.
*                WHEN 18. ls_dailyplan-day18 = ls_dailyplanning-PlannedQuantity.
*                WHEN 19. ls_dailyplan-day19 = ls_dailyplanning-PlannedQuantity.
*                WHEN 20. ls_dailyplan-day20 = ls_dailyplanning-PlannedQuantity.
*                WHEN 21. ls_dailyplan-day21 = ls_dailyplanning-PlannedQuantity.
*                WHEN 22. ls_dailyplan-day22 = ls_dailyplanning-PlannedQuantity.
*                WHEN 23. ls_dailyplan-day23 = ls_dailyplanning-PlannedQuantity.
*                WHEN 24. ls_dailyplan-day24 = ls_dailyplanning-PlannedQuantity.
*                WHEN 25. ls_dailyplan-day25 = ls_dailyplanning-PlannedQuantity.
*                WHEN 26. ls_dailyplan-day26 = ls_dailyplanning-PlannedQuantity.
*                WHEN 27. ls_dailyplan-day27 = ls_dailyplanning-PlannedQuantity.
*                WHEN 28. ls_dailyplan-day28 = ls_dailyplanning-PlannedQuantity.
*                WHEN 29. ls_dailyplan-day29 = ls_dailyplanning-PlannedQuantity.
*                WHEN 30. ls_dailyplan-day30 = ls_dailyplanning-PlannedQuantity.
*                WHEN 31. ls_dailyplan-day31 = ls_dailyplanning-PlannedQuantity.
*              ENDCASE.
*              " Stamp the row with the current timestamp and executing user
*              " for audit/tracking purposes.
*              ls_dailyplan-lastchangedat       = lv_timestamp.
*              ls_dailyplan-lastchangedby       = lv_user.
*              ls_dailyplan-updatedversiondate1 = cl_abap_context_info=>get_system_date( ).
*              ls_dailyplan-updatedversion1     = lv_plndindeprqmtversion.
*
*              " Persist the updated daily-plan row back to the database table.
*              MODIFY zdt_dailyplan FROM @ls_dailyplan.
*              " NOTE: sy-subrc <> 0 here means the MODIFY actually FAILED, yet the
*              " code sets HTTP status 204 (No Content), which normally signals success.
*              " This looks like it may be inverted logic but is left unchanged as requested.
*              IF sy-subrc <> 0.
*                response->set_status( i_code = 204 ).
*              ENDIF.
*            ENDIF.
*
*          ELSE.
*            " Commit failed - process error messages at header level
*            " Handle COMMIT ENTITIES Failures - Header Level Errors
*            " Loop through all reported messages tied to the planned independent
*            " requirement (header-level entity) from the COMMIT ENTITIES call.
*            LOOP AT ls_save_reported-plannedindependentrequirement
*                 INTO DATA(ls_header_msg).
*              " Check if this record has an error message
*              IF ls_header_msg-%msg IS NOT INITIAL.
*                TRY.
*                    " Extract the error message text from the message object
*                    " Calls the message object's interface method to render
*                    " the actual human-readable error text.
*                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
*                  CATCH cx_root.
*                    " If message extraction fails, use generic message
*                    " Fallback text in case the message object itself throws
*                    " an exception while being read.
*                    lv_msg_text = 'Error occurred'.
*                ENDTRY.
*                " Accumulate error messages with line breaks
*                " Append this header-level error to the running error message string,
*                " separated by newlines for readability.
*                lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*              ENDIF.
*            ENDLOOP.
*
*            " Set HTTP response status to 400 (Bad Request)
*            " Signals to the caller that the commit failed due to a client-side/data issue.
*            response->set_status( i_code = 400 ).
*            " Return accumulated error messages to client
*            " Sends the full collected error text back in the HTTP response body.
*            response->set_text( lv_error_msg ).
*          ENDIF.
*        ELSE.
*          " MODIFY ENTITIES failed - process error messages at header and item levels
*          " Handle MODIFY ENTITIES Failures - Header Level Errors
*          " Loop through header-level error messages reported during the MODIFY
*          " ENTITIES step (before any commit was attempted).
*          LOOP AT ls_reported-plannedindependentrequirement
*               INTO DATA(ls_mod_header_msg).
*            " Check if this record has an error message
*            IF ls_mod_header_msg-%msg IS NOT INITIAL.
*              TRY.
*                  " Extract the error message text
*                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
*                CATCH cx_root.
*                  " If message extraction fails, use generic message
*                  lv_msg_text = 'Error occurred'.
*              ENDTRY.
*              " Accumulate error messages with line breaks
*              lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          " Handle MODIFY ENTITIES Failures - Item Level Errors
*          " Loop through item-level (line item / period-specific) error messages
*          " reported during the MODIFY ENTITIES step.
*          LOOP AT ls_reported-plannedindependentrqmtitem
*               INTO DATA(ls_item_msg).
*            " Check if this item has an error message
*            IF ls_item_msg-%msg IS NOT INITIAL.
*              TRY.
*                  " Extract the error message text
*                  lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
*                CATCH cx_root.
*                  " If message extraction fails, use generic message
*                  lv_msg_text = 'Error occurred'.
*              ENDTRY.
*              " Get period label - convert YYYYMMDD to readable format
*              " This helps users identify which item caused the error
*              " Converts the raw internal period value of the failing item into a
*              " human-friendly DD.MM.YYYY string for the error message.
*              DATA(lv_period_label) = convert_period_to_label( CONV string( ls_item_msg-plndindeprqmtperiod ) ).
*              " Accumulate error messages with period information and line breaks
*              lv_error_msg = |{ lv_error_msg }Item Error (Period: { lv_period_label }):{ cl_abap_char_utilities=>newline }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.
*            ENDIF.
*          ENDLOOP.
*
*          " Set HTTP response status to 400 (Bad Request)
*          response->set_status( i_code = 400 ).
*          " Return accumulated error messages to client
*          response->set_text( lv_error_msg ).
*        ENDIF.
*      CATCH cx_root INTO DATA(lx_error).
*        " Catch-all exception handler for unexpected errors
*        " Examples: JSON parsing errors, network errors, system failures
*        " This safety net ensures any unhandled exception anywhere in the TRY block
*        " (e.g. malformed JSON, missing table entries, RAP framework exceptions)
*        " is caught instead of causing an unhandled dump.
*
*        " Set HTTP response status to 500 (Internal Server Error)
*        response->set_status( i_code = 500 ).
*        " Return the exception text to client
*        " Sends the exception's textual description back to the caller for diagnosis.
*        response->set_text( lx_error->get_text( ) ).
*    ENDTRY.
*  ENDMETHOD.
*
*
*  METHOD convert_period_to_label.
*    "======================================================================
*    " METHOD: convert_period_to_label
*    "======================================================================
*    " PURPOSE:
*    "   Converts period date from internal format (YYYYMMDD) to a
*    "   human-readable format (DD.MM.YYYY) suitable for display in
*    "   error messages and logs.
*    "
*    " PARAMETERS:
*    "   iv_period:   Input period in YYYYMMDD format (8 characters)
*    "               Example: '20240115' represents January 15, 2024
*    "
*    " RETURNS:
*    "   rv_label:    Formatted period as DD.MM.YYYY
*    "               Example: '15.01.2024'
*    "               If input is not valid 8-char format, returns original
*    "
*    " EXAMPLES:
*    "   Input:  '20240115'  -> Output: '15.01.2024'
*    "   Input:  '20231231'  -> Output: '31.12.2023'
*    "   Input:  '202412'    -> Output: '202412' (returned as-is, invalid length)
*    "======================================================================
*
*
*    " Convert period format YYYYMMDD to readable format DD.MM.YYYY
*    " Local helper variables to hold the extracted year, month and day substrings.
*    DATA: lv_year  TYPE string,
*          lv_month TYPE string,
*          lv_day   TYPE string.
*
*    " Check if the input is exactly 8 characters (valid YYYYMMDD format)
*    " Guards against malformed/unexpected input lengths before slicing the string.
*    IF strlen( iv_period ) = 8.
*      " Extract year (characters 1-4)
*      lv_year = iv_period(4).
*      " Extract month (characters 5-6, starting at position 4)
*      lv_month = iv_period+4(2).
*      " Extract day (characters 7-8, starting at position 6)
*      lv_day = iv_period+6(2).
*      " Format and return as DD.MM.YYYY
*      rv_label = |{ lv_day }.{ lv_month }.{ lv_year }|.
*    ELSE.
*      " If input is not 8 characters, return it unchanged
*      " This prevents errors when period format is unexpected
*      rv_label = iv_period.
*    ENDIF.
*  ENDMETHOD.
*ENDCLASS.

CLASS zcl_productionplanchange DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_planchange,
             plannedquantity TYPE string,
           END OF ty_planchange.

    INTERFACES if_http_service_extension.

  PROTECTED SECTION.

  PRIVATE SECTION.

    METHODS convert_period_to_label
      IMPORTING iv_period       TYPE string
      RETURNING VALUE(rv_label) TYPE string.

ENDCLASS.



CLASS ZCL_PRODUCTIONPLANCHANGE IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.

    DATA: lv_error_msg     TYPE string,
          lv_msg_text      TYPE string,
          lv_timestamp     TYPE timestampl,
          lv_user          TYPE string,
          lv_product       TYPE string,
          lv_plant         TYPE string,
          lv_mrparea       TYPE string,
          lv_req_type      TYPE string,
          lv_version       TYPE string,
          lv_req_plan      TYPE string,
          lv_req_segment   TYPE string,
          lv_period        TYPE string,
          lv_period_type   TYPE string,
          lv_year          TYPE string,
          lv_month         TYPE string,
          lv_day           TYPE string,
          lv_headerid      TYPE zdt_pp_zmd61-headerid,
          lv_quantity      TYPE string,
          lv_period_len    TYPE i,
          lv_year_num      TYPE i,
          lv_month_num     TYPE i,
          lv_day_num       TYPE i,
          lv_days_in_month TYPE i,
          lv_fieldname     TYPE string.

    DATA: ls_planchange TYPE ty_planchange,
          ls_dailyplan  TYPE zdt_dailyplan,
          ls_monthplan  TYPE zdt_monthplan.

    DATA: lt_headers TYPE STANDARD TABLE OF zdt_pp_zmd61,
          lt_daily   TYPE STANDARD TABLE OF zdt_dailyplan,
          lt_monthly TYPE STANDARD TABLE OF zdt_monthplan.

    TRY.

        "------------------------------------------------------------
        " 1. Read request parameters and payload
        "------------------------------------------------------------

        DATA(req)         = request->get_form_fields( ).
        DATA(req_payload) = request->get_text( ).

        "------------------------------------------------------------
        " 2. Extract URL parameters
        "------------------------------------------------------------

        LOOP AT req INTO DATA(ls_param).

          CASE to_lower( ls_param-name ).

            WHEN 'product'.
              lv_product = ls_param-value.

            WHEN 'plant'.
              lv_plant = ls_param-value.

            WHEN 'mrparea'.
              lv_mrparea = ls_param-value.

            WHEN 'plndindeprqmttype'.
              lv_req_type = ls_param-value.

            WHEN 'plndindeprqmtversion'.
              lv_version = ls_param-value.

            WHEN 'requirementplan'.
              lv_req_plan = ls_param-value.

            WHEN 'requirementsegment'.
              lv_req_segment = ls_param-value.

            WHEN 'plndindeprqmtperiod'.
              lv_period = ls_param-value.

            WHEN 'periodtype'.
              lv_period_type = ls_param-value.

          ENDCASE.

        ENDLOOP.

        "------------------------------------------------------------
        " 3. Normalize request parameters
        "------------------------------------------------------------

        CONDENSE lv_product.
        CONDENSE lv_plant.
        CONDENSE lv_mrparea.
        CONDENSE lv_req_type.
        CONDENSE lv_version.
        CONDENSE lv_period.
        CONDENSE lv_period_type.

        TRANSLATE lv_period_type TO UPPER CASE.


        REPLACE ALL OCCURRENCES OF REGEX '\s'
          IN lv_period WITH ''.


        IF lv_product IS INITIAL
          OR lv_plant IS INITIAL
          OR lv_period IS INITIAL
          OR lv_period_type IS INITIAL.

          response->set_status( i_code = 400 ).
          response->set_text(
            'Missing required parameters: Product, Plant, PlndIndepRqmtPeriod or PeriodType.'
          ).
          RETURN.

        ENDIF.

        IF lv_period_type <> 'D'
          AND lv_period_type <> 'M'.

          response->set_status( i_code = 400 ).
          response->set_text(
            'PeriodType must be D or M.'
          ).
          RETURN.

        ENDIF.

        "------------------------------------------------------------
        " 5. Validate period format
        "    D -> YYYYMMDD (8 digits)
        "    M -> YYYYMM   (6 digits), YYYYMM01 also accepted
        "------------------------------------------------------------

        lv_period_len = strlen( lv_period ).

        IF lv_period CN '0123456789'.

          response->set_status( i_code = 400 ).
          response->set_text(
            |Invalid PlndIndepRqmtPeriod='{ lv_period }'. Only digits are allowed.|
          ).
          RETURN.

        ENDIF.

        IF lv_period_type = 'D'.

          IF lv_period_len <> 8.

            response->set_status( i_code = 400 ).
            response->set_text(
              |Invalid PlndIndepRqmtPeriod='{ lv_period }', length={ lv_period_len }. For PeriodType D expected YYYYMMDD with exactly 8 digits.|
            ).
            RETURN.

          ENDIF.

        ELSE.

          IF lv_period_len <> 6
            AND lv_period_len <> 8.

            response->set_status( i_code = 400 ).
            response->set_text(
              |Invalid PlndIndepRqmtPeriod='{ lv_period }', length={ lv_period_len }. For PeriodType M expected YYYYMM (or YYYYMM01).|
            ).
            RETURN.

          ENDIF.

        ENDIF.

        lv_year  = lv_period(4).
        lv_month = lv_period+4(2).

        lv_year_num  = lv_year.
        lv_month_num = lv_month.

        IF lv_month_num < 1 OR lv_month_num > 12.

          response->set_status( i_code = 400 ).
          response->set_text(
            'Invalid month in PlndIndepRqmtPeriod.'
          ).
          RETURN.

        ENDIF.

        IF lv_period_type = 'D'.

          lv_day     = lv_period+6(2).
          lv_day_num = lv_day.

          CASE lv_month_num.

            WHEN 1 OR 3 OR 5 OR 7 OR 8 OR 10 OR 12.
              lv_days_in_month = 31.

            WHEN 4 OR 6 OR 9 OR 11.
              lv_days_in_month = 30.

            WHEN 2.

              "Leap year: divisible by 400, or divisible by 4
              "but not divisible by 100
              IF ( lv_year_num MOD 400 = 0 )
                OR ( lv_year_num MOD 4 = 0
                     AND lv_year_num MOD 100 <> 0 ).

                lv_days_in_month = 29.

              ELSE.

                lv_days_in_month = 28.

              ENDIF.

          ENDCASE.

          IF lv_day_num < 1
            OR lv_day_num > lv_days_in_month.

            response->set_status( i_code = 400 ).
            response->set_text(
              'Invalid calendar date in PlndIndepRqmtPeriod. Expected YYYYMMDD.'
            ).
            RETURN.

          ENDIF.

        ELSEIF lv_period_len = 8.

          "Monthly period given as a full date must be the first day
          IF lv_period+6(2) <> '01'.

            response->set_status( i_code = 400 ).
            response->set_text(
              'For PeriodType M, PlndIndepRqmtPeriod must be YYYYMM or the first day of the month, for example 20261001.'
            ).
            RETURN.

          ENDIF.

        ENDIF.

        IF req_payload IS INITIAL.

          response->set_status( i_code = 400 ).
          response->set_text(
            'Request JSON payload is empty.'
          ).
          RETURN.

        ENDIF.

        /ui2/cl_json=>deserialize(
          EXPORTING
            json = req_payload
          CHANGING
            data = ls_planchange
        ).

        lv_quantity = ls_planchange-plannedquantity.
        CONDENSE lv_quantity.

        IF lv_quantity IS INITIAL.

          response->set_status( i_code = 400 ).
          response->set_text(
            'PlannedQuantity is required in the JSON payload.'
          ).
          RETURN.

        ENDIF.

        MODIFY ENTITIES OF i_plndindeprqmttp
          ENTITY plannedindependentrqmtitem
          UPDATE FROM VALUE #(
            (
              product                  = lv_product
              plant                    = lv_plant
              mrparea                  = lv_mrparea
              plndindeprqmtversion     = lv_version
              plndindeprqmttype        = lv_req_type
              requirementplan          = lv_req_plan
              requirementsegment       = lv_req_segment
              plndindeprqmtperiod      = lv_period
              periodtype               = lv_period_type
              plannedquantity          = lv_quantity
              %control-plannedquantity = if_abap_behv=>mk-on
            )
          )
          FAILED DATA(ls_failed)
          REPORTED DATA(ls_reported).

        IF ls_failed IS NOT INITIAL.

          LOOP AT ls_reported-plannedindependentrqmtitem
            INTO DATA(ls_item_error).

            IF ls_item_error-%msg IS BOUND.

              lv_msg_text =
                ls_item_error-%msg->if_message~get_text( ).

              lv_error_msg =
                |{ lv_error_msg }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.

            ENDIF.

          ENDLOOP.

          IF lv_error_msg IS INITIAL.

            lv_error_msg =
              'PIR update failed. Check the product, plant, period and period type.'.

          ENDIF.

          response->set_status( i_code = 400 ).
          response->set_text( lv_error_msg ).
          RETURN.

        ENDIF.


        COMMIT ENTITIES
          RESPONSE OF i_plndindeprqmttp
          FAILED DATA(ls_save_failed)
          REPORTED DATA(ls_save_reported).

        IF ls_save_failed IS NOT INITIAL.

          CLEAR lv_error_msg.

          LOOP AT ls_save_reported-plannedindependentrqmtitem
            INTO DATA(ls_save_error).

            IF ls_save_error-%msg IS BOUND.

              lv_msg_text =
                ls_save_error-%msg->if_message~get_text( ).

              lv_error_msg =
                |{ lv_error_msg }{ lv_msg_text }{ cl_abap_char_utilities=>newline }|.

            ENDIF.

          ENDLOOP.

          IF lv_error_msg IS INITIAL.

            lv_error_msg =
              'PIR save failed during COMMIT ENTITIES.'.

          ENDIF.

          response->set_status( i_code = 400 ).
          response->set_text( lv_error_msg ).
          RETURN.

        ENDIF.


        SELECT *
          FROM zdt_pp_zmd61
          WHERE materialcode1 = @lv_product
            AND plant1        = @lv_plant
          INTO TABLE @lt_headers.

        IF lt_headers IS INITIAL.

          response->set_status( i_code = 404 ).
          response->set_text(
            'PIR updated, but no matching product and plant were found in ZDT_PP_ZMD61.'
          ).
          RETURN.

        ENDIF.

        SORT lt_headers BY serialno1 DESCENDING.

        READ TABLE lt_headers INTO DATA(ls_header) INDEX 1.

        IF sy-subrc <> 0
          OR ls_header-headerid IS INITIAL.

          response->set_status( i_code = 404 ).
          response->set_text(
            'PIR updated, but the custom plan header could not be identified.'
          ).
          RETURN.

        ENDIF.

        lv_headerid = ls_header-headerid.

        GET TIME STAMP FIELD lv_timestamp.

        lv_user =
          cl_abap_context_info=>get_user_technical_name( ).


        IF lv_period_type = 'D'.

          SELECT *
            FROM zdt_dailyplan
            WHERE headerid = @lv_headerid
              AND year1    = @lv_year
            INTO TABLE @lt_daily.

          IF lt_daily IS INITIAL.

            response->set_status( i_code = 404 ).
            response->set_text(
              'PIR updated, but no daily-plan rows were found for the year.'
            ).
            RETURN.

          ENDIF.

          SORT lt_daily BY serialno1 DESCENDING.

          CLEAR ls_dailyplan.

          LOOP AT lt_daily INTO DATA(ls_daily_candidate).

            IF ls_daily_candidate-month1 = lv_month
              AND ls_daily_candidate-versionactive1 = lv_version.

              ls_dailyplan = ls_daily_candidate.
              EXIT.

            ENDIF.

          ENDLOOP.

          IF ls_dailyplan IS INITIAL.

            response->set_status( i_code = 404 ).
            response->set_text(
              'PIR updated, but no daily-plan row matches the requested month and version.'
            ).
            RETURN.

          ENDIF.

          "Update the requested day column (DAY1 .. DAY31)
          lv_fieldname = |DAY{ lv_day_num }|.

          ASSIGN COMPONENT lv_fieldname OF STRUCTURE ls_dailyplan
            TO FIELD-SYMBOL(<lv_day_field>).

          IF sy-subrc <> 0.

            response->set_status( i_code = 400 ).
            response->set_text(
              'Invalid day in PlndIndepRqmtPeriod.'
            ).
            RETURN.

          ENDIF.

          <lv_day_field> = lv_quantity.

          ls_dailyplan-lastchangedat =
            lv_timestamp.

          ls_dailyplan-lastchangedby =
            lv_user.

          ls_dailyplan-updatedversiondate1 =
            cl_abap_context_info=>get_system_date( ).

          ls_dailyplan-updatedversion1 =
            lv_version.

          MODIFY zdt_dailyplan FROM @ls_dailyplan.

          IF sy-subrc <> 0.

            response->set_status( i_code = 500 ).
            response->set_text(
              'PIR updated, but saving the daily-plan row failed.'
            ).
            RETURN.

          ENDIF.

          COMMIT WORK AND WAIT.


        ELSEIF lv_period_type = 'M'.

          SELECT *
            FROM zdt_monthplan
            WHERE headerid = @lv_headerid
              AND year1    = @lv_year
              AND version1 = @lv_version
            INTO TABLE @lt_monthly.

          IF lt_monthly IS INITIAL.

            response->set_status( i_code = 404 ).
            response->set_text(
              'PIR updated, but no monthly-plan row was found for the year and version.'
            ).
            RETURN.

          ENDIF.

          SORT lt_monthly BY serialno1 DESCENDING.

          READ TABLE lt_monthly INTO ls_monthplan INDEX 1.

          IF sy-subrc <> 0.

            response->set_status( i_code = 404 ).
            response->set_text(
              'PIR updated, but the monthly-plan row could not be selected.'
            ).
            RETURN.

          ENDIF.

          "Update the requested month column (MONTH1 .. MONTH12)
          lv_fieldname = |MONTH{ lv_month_num }|.

          ASSIGN COMPONENT lv_fieldname OF STRUCTURE ls_monthplan
            TO FIELD-SYMBOL(<lv_month_field>).

          IF sy-subrc <> 0.

            response->set_status( i_code = 400 ).
            response->set_text(
              'Invalid month in PlndIndepRqmtPeriod.'
            ).
            RETURN.

          ENDIF.

          <lv_month_field> = lv_quantity.

          ls_monthplan-lastchangedat =
            lv_timestamp.

          ls_monthplan-lastchangedby =
            lv_user.

          ls_monthplan-updatedversiondate1 =
            cl_abap_context_info=>get_system_date( ).

          ls_monthplan-updatedversion1 =
            lv_version.

          MODIFY zdt_monthplan FROM @ls_monthplan.

          IF sy-subrc <> 0.

            response->set_status( i_code = 500 ).
            response->set_text(
              'PIR updated, but saving the monthly-plan row failed.'
            ).
            RETURN.

          ENDIF.

          COMMIT WORK AND WAIT.

        ENDIF.

        response->set_status( i_code = 200 ).

        response->set_header_field(
          i_name  = 'Access-Control-Allow-Origin'
          i_value = '*'
        ).

        response->set_header_field(
          i_name  = 'Content-Type'
          i_value = 'text/plain; charset=utf-8'
        ).

        response->set_text(
          |PIR and custom plan updated successfully. Product={ lv_product }, Plant={ lv_plant }, Period={ lv_period }, PeriodType={ lv_period_type }, PlannedQuantity={ lv_quantity }.|
        ).

      CATCH cx_root INTO DATA(lx_error).

        response->set_status( i_code = 500 ).
        response->set_text( lx_error->get_text( ) ).

    ENDTRY.

  ENDMETHOD.


  METHOD convert_period_to_label.

    DATA: lv_year  TYPE string,
          lv_month TYPE string,
          lv_day   TYPE string.

    IF strlen( iv_period ) = 8.

      lv_year  = iv_period(4).
      lv_month = iv_period+4(2).
      lv_day   = iv_period+6(2).

      rv_label = |{ lv_day }.{ lv_month }.{ lv_year }|.

    ELSEIF strlen( iv_period ) = 6.

      lv_year  = iv_period(4).
      lv_month = iv_period+4(2).

      rv_label = |{ lv_month }.{ lv_year }|.

    ELSE.

      rv_label = iv_period.

    ENDIF.

  ENDMETHOD.
ENDCLASS.
