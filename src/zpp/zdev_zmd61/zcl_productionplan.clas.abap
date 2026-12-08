"======================================================================
" CLASS: zcl_productionplan
"======================================================================
" PURPOSE:
"   This class handles HTTP requests for creating Planned Independent
"   Requirements (PIR) in SAP. It receives JSON payloads containing
"   production planning data, validates them, and creates PIR headers
"   and line items in the system via the CDS Data Model i_plndindeprqmttp.
"
" RESPONSIBILITY:
"   - Receive and parse JSON payloads from HTTP POST requests
"   - Map JSON data to internal ABAP data structures
"   - Create PIR headers and items using RAP (MODIFY ENTITIES)
"   - Handle errors at header and item levels
"   - Return appropriate HTTP responses with status codes
"   - Format error messages for end-user consumption
"======================================================================
CLASS zcl_productionplan DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    "====================================================================
    " Type: ty_plnd_indep_rqmt_item
    " Purpose: Structure to represent a single planned independent
    "          requirement line item (details for a specific period)
    " Fields:
    "   - product:              Product/Material number
    "   - plant:                Manufacturing plant code
    "   - plndindeprqmtversion: PIR version identifier
    "   - plndindeprqmtperiod:  Planning period (YYYYMMDD format)
    "   - periodtype:           Type of period (DAY, WEEK, MONTH, etc.)
    "   - plannedquantity:      Quantity planned for this period
    "   - unitofmeasure:        Unit of measurement (EA, KG, L, etc.)
    "====================================================================
    TYPES: BEGIN OF ty_plnd_indep_rqmt_item,
             product              TYPE string,
             plant                TYPE string,
             plndindeprqmtversion TYPE string,
             plndindeprqmtperiod  TYPE string,
             periodtype           TYPE string,
             plannedquantity      TYPE string,
             unitofmeasure        TYPE string,
           END OF ty_plnd_indep_rqmt_item.

    "====================================================================
    " Type: ty_plnd_indep_rqmt_items
    " Purpose: Internal table containing multiple PIR line items
    " Key: Non-unique composite key on product, plant, version, period
    "====================================================================
    TYPES ty_plnd_indep_rqmt_items TYPE TABLE OF ty_plnd_indep_rqmt_item
      WITH NON-UNIQUE KEY product plant plndindeprqmtversion plndindeprqmtperiod.

    "====================================================================
    " Type: ty_to_plnd_indep_rqmt_item
    " Purpose: Wrapper structure containing the collection of line items
    " Used for hierarchical JSON deserialization (1:N relationship)
    "====================================================================
    TYPES: BEGIN OF ty_to_plnd_indep_rqmt_item,
             results TYPE ty_plnd_indep_rqmt_items,
           END OF ty_to_plnd_indep_rqmt_item.

    "====================================================================
    " Type: ty_plnd_indep_rqmt
    " Purpose: Structure to represent the complete PIR header with details
    " This mirrors the JSON input structure and CDS entity structure
    " Fields:
    "   - product:              Product/Material number
    "   - plant:                Manufacturing plant (also used as MRP area)
    "   - plndindeprqmtversion: PIR version identifier
    "   - plndindeprqmtisactive: Flag indicating if PIR is active
    "   - plndindeprqmttype:    Type of PIR (independent demand type)
    "   - to_plndindeprqmtitem: Navigation property to line items
    "====================================================================
    TYPES: BEGIN OF ty_plnd_indep_rqmt,
             product               TYPE string,
             plant                 TYPE string,
             plndindeprqmtversion  TYPE string,
             plndindeprqmtisactive TYPE string,
             plndindeprqmttype     TYPE string,
             to_plndindeprqmtitem  TYPE ty_to_plnd_indep_rqmt_item,
           END OF ty_plnd_indep_rqmt.

    "====================================================================
    " Interface: if_http_service_extension
    " Purpose: Enables this class to be registered as an HTTP endpoint
    " Requires implementation of handle_request method
    "====================================================================
    INTERFACES if_http_service_extension .
  PROTECTED SECTION.
  PRIVATE SECTION.

    "====================================================================
    " Method: format_error_message
    " Purpose: Cleans and formats technical error messages for user display
    " Transformations:
    "   - Removes special characters (& ampersands)
    "   - Translates technical field names to user-friendly labels
    "   - Corrects spelling errors in messages
    " Parameters:
    "   - iv_message:     Input error message from system
    " Returns:
    "   - rv_formatted:   Cleaned and translated error message
    "====================================================================
    METHODS format_error_message IMPORTING iv_message          TYPE string
                                 RETURNING VALUE(rv_formatted) TYPE string.

    "====================================================================
    " Method: convert_period_to_label
    " Purpose: Converts period date format from YYYYMMDD to readable DD.MM.YYYY
    " Example: 20240115 becomes 15.01.2024
    " Parameters:
    "   - iv_period:   Input period in YYYYMMDD format
    " Returns:
    "   - rv_label:    Formatted period as DD.MM.YYYY
    "====================================================================
    METHODS convert_period_to_label IMPORTING iv_period       TYPE string
                                    RETURNING VALUE(rv_label) TYPE string.
ENDCLASS.



CLASS ZCL_PRODUCTIONPLAN IMPLEMENTATION.


  METHOD if_http_service_extension~handle_request.
    "======================================================================
    " METHOD: if_http_service_extension~handle_request
    "======================================================================
    " PURPOSE:
    "   Main entry point for HTTP request handling. Orchestrates the entire
    "   flow of receiving JSON data, creating PIR header and items, and
    "   returning appropriate HTTP responses.
    "
    " FLOW:
    "   1. Extract form fields and JSON payload from HTTP request
    "   2. Deserialize JSON to ABAP data structure
    "   3. Create PIR header using MODIFY ENTITIES
    "   4. Create PIR line items using deep insert
    "   5. Commit the transaction
    "   6. On success, additionally persist a denormalized "flat" copy
    "      of the plan into custom Z-tables (zdt_pp_zmd61 / zdt_dailyplan /
    "      zdt_monthplan) for reporting/legacy consumption, pivoting the
    "      day-level and month-level items into single wide rows
    "   7. Handle errors at each step and return appropriate HTTP status
    "
    " ERROR HANDLING:
    "   - Header-level errors (MODIFY ENTITIES)
    "   - Header-level errors (COMMIT ENTITIES)
    "   - Item-level errors
    "   - Generic exceptions
    "======================================================================
    DATA: lv_error_msg     TYPE string,
          lv_pir_number    TYPE string,
          lv_msg_text      TYPE string,
          lv_formatted_msg TYPE string.

    " Getting the Fields sent at the URL
    DATA(req) = request->get_form_fields(  ).
    " Getting the Payload sent at the POST call
    DATA(req_payload) = request->get_text(  ).

    " Deep Structure(Workarea) to Receive the Payload
    DATA: ls_plnd_indpndnt_req TYPE ty_plnd_indep_rqmt.

    " Internal tables that buffer the rows to be inserted into the
    " custom Z reporting tables (one row per header / daily-plan / monthly-plan)
    DATA: lt_zmd61      TYPE TABLE OF zdt_pp_zmd61,
          lt_dailyplan  TYPE TABLE OF zdt_dailyplan,
          lt_montlyplan TYPE TABLE OF zdt_monthplan.

    " Subsets of the incoming line items filtered by periodtype, used to
    " build the single pivoted "wide" row (one column per day/month) for
    " the daily and monthly Z-tables respectively
    DATA: lt_daily_items   TYPE STANDARD TABLE OF ty_plnd_indep_rqmt_item WITH DEFAULT KEY,
          lt_monthly_items TYPE STANDARD TABLE OF ty_plnd_indep_rqmt_item WITH DEFAULT KEY,
          lt_daily_plan    TYPE TABLE OF zi_planneddetails.
    TRY.

        " Transfer JSON Data to the WorkArea
        " Uses XCO API (SAP's modern XML/JSON processing library)
        " Deserializes the JSON payload into the ABAP structure
        xco_cp_json=>data->from_string( req_payload )->write_to( REF #( ls_plnd_indpndnt_req ) ).

        " Set CORS header to allow requests from any origin (*)
        response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).

        " Allow credentials (cookies, authentication) in cross-origin requests
        response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).

        " Create PIR header and items using RAP (Restful ABAP Programming)
        " This is a two-level MODIFY ENTITIES operation:
        "   Level 1: Create the PIR header record
        "   Level 2: Create line items via deep insert (navigation)
        " The operation is transactional but NOT yet committed
        MODIFY ENTITIES OF i_plndindeprqmttp
           ENTITY plannedindependentrequirement
             " Action: CREATE - Insert new PIR header record
             " Fields: Specify which fields to populate from the input
             CREATE FIELDS ( product plant mrparea plndindeprqmtversion plndindeprqmttype
                              requirementplan requirementsegment plndindeprqmtisactive )
             " WITH VALUE: Provide the data values for the new header record
             WITH VALUE #( (
                 " %cid: Client ID for this record (used for deep insert relationships)
                 %cid                  = 'HEADER_CID_1'
                 " Product/Material number from input JSON
                 product               = ls_plnd_indpndnt_req-product
                 " Plant code from input JSON
                 plant                 = ls_plnd_indpndnt_req-plant
                 " MRP (Material Requirements Planning) area - set to same as plant
                 mrparea               = ls_plnd_indpndnt_req-plant
                 " PIR version identifier from input JSON
                 plndindeprqmtversion  = ls_plnd_indpndnt_req-plndindeprqmtversion
                 " Type of PIR (e.g., DEMAND_FORECAST, SALES_ORDER, etc.)
                 plndindeprqmttype     = ls_plnd_indpndnt_req-plndindeprqmttype
                 " Active status flag from input JSON
                 plndindeprqmtisactive = ls_plnd_indpndnt_req-plndindeprqmtisactive
             ) )
           ENTITY plannedindependentrequirement
             " Second operation: Create line items via deep insert
             " This uses the navigation property _plndindeprqmtitem to create
             " child records linked to the header we just created
             CREATE BY \_plndindeprqmtitem
             " Fields: Specify which fields to populate in the line items
             FIELDS ( product plant mrparea plndindeprqmtversion plndindeprqmtperiod periodtype plannedquantity )
             " WITH VALUE: Provide the data values for each line item
             WITH VALUE #( (
                 " %cid_ref: Reference to the parent header (HEADER_CID_1)
                 %cid_ref = 'HEADER_CID_1'
                 " %target: Table of line items to create using FOR loop
                 %target  = VALUE #( FOR ls_item IN ls_plnd_indpndnt_req-to_plndindeprqmtitem-results
                                      INDEX INTO lv_idx (
                     " %cid: Unique client ID for this item
                     %cid                 = |ITEM_CID_{ lv_idx }|
                     " Copy values from input JSON item
                     product              = ls_item-product
                     plant                = ls_item-plant
                     mrparea              = ls_plnd_indpndnt_req-plant
                     plndindeprqmtversion = ls_item-plndindeprqmtversion
                     plndindeprqmtperiod  = ls_item-plndindeprqmtperiod
                     periodtype           = ls_item-periodtype
                     plannedquantity      = ls_item-plannedquantity
                 ) )
             ) )
         " MAPPED: Receives the key values assigned to newly created records
         " (used to extract the PIR number for response)
         MAPPED   DATA(ls_mapped)
         " FAILED: Receives records that failed to be created
         FAILED   DATA(ls_failed)
         " REPORTED: Receives error/warning messages for each failed operation
         REPORTED DATA(ls_reported).


        " Check if any records failed during MODIFY ENTITIES
        IF ls_failed IS INITIAL.
          " No failures - proceed to commit the transaction
          COMMIT ENTITIES
            RESPONSE OF i_plndindeprqmttp
            FAILED   DATA(ls_save_failed)
            REPORTED DATA(ls_save_reported).

          " Check if commit was successful
          IF ls_save_failed IS INITIAL.
            " Commit succeeded - return success response
            " Extract PIR details
            DATA(ls_pir) = ls_mapped-plannedindependentrequirement[ 1 ].
            lv_pir_number = |Product: { ls_pir-product } Plant: { ls_pir-plant } Requirements type: { ls_pir-plndindeprqmttype } Version: { ls_pir-plndindeprqmtversion }|.

            " Generate unique 16-byte hex UUIDs to link the header row with
            " its corresponding daily/monthly child rows in the Z-tables
            " below (these are independent of the RAP %cid values above)
            DATA(lv_headerid) = cl_system_uuid=>create_uuid_x16_static( ).
            DATA(lv_childid) = cl_system_uuid=>create_uuid_x16_static( ).

            " Determine the next available serial numbers for each Z-table
            " by reading the current maximum and incrementing - acts as a
            " simple, non-gap-free running counter / primary key component
            SELECT MAX( serialno1 )
                FROM zdt_pp_zmd61
            INTO @DATA(lv_serial_h)."#EC CI_NOWHERE

            SELECT MAX( serialno1 )
                FROM zdt_dailyplan
            INTO @DATA(lv_serial_d). "#EC CI_NOWHERE

            SELECT MAX( serialno1 )
                FROM zdt_monthplan
            INTO @DATA(lv_serial_m). "#EC CI_NOWHERE

            lv_serial_h += 1.

            " Look up the product's descriptive text in the logon language
            " so the header row stores a human-readable material description
            " alongside the raw product code
            SELECT SINGLE productname
                FROM i_producttext
                WHERE language = @sy-langu
                AND product = @ls_plnd_indpndnt_req-product
            INTO @DATA(lv_productname).

            " Capture a single creation timestamp/user so header and all
            " child rows created in this request share identical audit data
            DATA: lv_timestamp TYPE timestampl.
            GET TIME STAMP FIELD lv_timestamp.
            DATA(lv_user)       = cl_abap_context_info=>get_user_technical_name( ).


            " Build and insert the single header row for this PIR into the
            " custom reporting table zdt_pp_zmd61 (one row per PIR created)
            APPEND VALUE #(
              headerid             = lv_headerid
              serialno1            = lv_serial_h
              plant1               = ls_plnd_indpndnt_req-plant
              materialcode1        = ls_plnd_indpndnt_req-product
              materialdescription1 = lv_productname
              createdat            = lv_timestamp
              createdby            = lv_user
              lastchangedby        = lv_user
              lastchangedat        = lv_timestamp
            ) TO lt_zmd61.

            INSERT zdt_pp_zmd61 FROM TABLE @lt_zmd61.
            IF sy-subrc = 0.

              " Helper variables used to extract day/month/year components
              " from the YYYYMMDD period string and to hold the quantity
              " before it is cast into the target table's day/month column
              DATA: lv_day_num   TYPE n LENGTH 2,
                    lv_month_num TYPE n LENGTH 2,
*                    lv_year_str  TYPE char4,
                    lv_year_str  TYPE c LENGTH 4,
                    lv_qty       TYPE i.


              SELECT plndindeprqmtinternalid,
                     product,
                     plant,
                     plndindeprqmtversion,
                     plndindeprqmttype,
                     plndindeprqmtperiod,
                     plndindeprqmtisactive,
                     requirementplan,
                     requirementsegment,
                     productname,
                     periodtype,
                     baseunit,
                     plannedquantity
              FROM zi_planneddetails
              WHERE product              = @ls_plnd_indpndnt_req-product
                AND plant                = @ls_plnd_indpndnt_req-plant
                AND plndindeprqmttype    = @ls_plnd_indpndnt_req-plndindeprqmttype
                AND plndindeprqmtversion = @ls_plnd_indpndnt_req-plndindeprqmtversion
              INTO TABLE @DATA(lt_dailyplanning).

              " ---------- Build DAILY plan rows (PeriodType = 'D') ----------
              " First collect all incoming line items that represent daily
              " buckets (periodtype = 'D') into their own table, since they
              " will all be pivoted into ONE wide row (one column per day)
              LOOP AT lt_dailyplanning INTO DATA(ls_itemdata) WHERE periodtype = `D`.
                APPEND ls_itemdata TO lt_daily_plan.
                CLEAR ls_itemdata.
              ENDLOOP.

              IF lt_daily_plan IS NOT INITIAL.
                lv_serial_d += 1.

                " Initialize the single wide daily row using shared/header
                " level values taken from the first daily item (UOM, year,
                " month are assumed identical across all daily items in
                " this request, since they belong to the same plan/period)
                DATA(ls_daily_row) = VALUE zdt_dailyplan(
                  headerid            = lv_headerid
                  childid             = cl_system_uuid=>create_uuid_x16_static( )
                  serialno1           = lv_serial_d
                  versionactive1      = ls_plnd_indpndnt_req-plndindeprqmtversion
                  uom1                = lt_daily_plan[ 1 ]-BaseUnit
                  updatedversion1     = ls_plnd_indpndnt_req-plndindeprqmtversion
                  updatedversiondate1 = sy-datum
                  year1               = lt_daily_plan[ 1 ]-plndindeprqmtperiod(4)
                  month1              = lt_daily_plan[ 1 ]-plndindeprqmtperiod+4(2)
                  createdat           = lv_timestamp
                  createdby           = lv_user
                  lastchangedby       = lv_user
                  lastchangedat       = lv_timestamp
                ).

                " Now loop through every daily item and pivot its quantity
                " into the matching day1..day31 column based on the day
                " portion (positions 7-8) of its YYYYMMDD period value
                LOOP AT lt_daily_plan INTO ls_itemdata.
                  lv_day_num = ls_itemdata-plndindeprqmtperiod+6(2).
                  lv_qty     = ls_itemdata-plannedquantity.

                  CASE lv_day_num.
                    WHEN 1.  ls_daily_row-day1  = lv_qty.
                    WHEN 2.  ls_daily_row-day2  = lv_qty.
                    WHEN 3.  ls_daily_row-day3  = lv_qty.
                    WHEN 4.  ls_daily_row-day4  = lv_qty.
                    WHEN 5.  ls_daily_row-day5  = lv_qty.
                    WHEN 6.  ls_daily_row-day6  = lv_qty.
                    WHEN 7.  ls_daily_row-day7  = lv_qty.
                    WHEN 8.  ls_daily_row-day8  = lv_qty.
                    WHEN 9.  ls_daily_row-day9  = lv_qty.
                    WHEN 10. ls_daily_row-day10 = lv_qty.
                    WHEN 11. ls_daily_row-day11 = lv_qty.
                    WHEN 12. ls_daily_row-day12 = lv_qty.
                    WHEN 13. ls_daily_row-day13 = lv_qty.
                    WHEN 14. ls_daily_row-day14 = lv_qty.
                    WHEN 15. ls_daily_row-day15 = lv_qty.
                    WHEN 16. ls_daily_row-day16 = lv_qty.
                    WHEN 17. ls_daily_row-day17 = lv_qty.
                    WHEN 18. ls_daily_row-day18 = lv_qty.
                    WHEN 19. ls_daily_row-day19 = lv_qty.
                    WHEN 20. ls_daily_row-day20 = lv_qty.
                    WHEN 21. ls_daily_row-day21 = lv_qty.
                    WHEN 22. ls_daily_row-day22 = lv_qty.
                    WHEN 23. ls_daily_row-day23 = lv_qty.
                    WHEN 24. ls_daily_row-day24 = lv_qty.
                    WHEN 25. ls_daily_row-day25 = lv_qty.
                    WHEN 26. ls_daily_row-day26 = lv_qty.
                    WHEN 27. ls_daily_row-day27 = lv_qty.
                    WHEN 28. ls_daily_row-day28 = lv_qty.
                    WHEN 29. ls_daily_row-day29 = lv_qty.
                    WHEN 30. ls_daily_row-day30 = lv_qty.
                    WHEN 31. ls_daily_row-day31 = lv_qty.
                  ENDCASE.
                ENDLOOP.

                " Persist the single pivoted daily row for this PIR
                APPEND ls_daily_row TO lt_dailyplan.
                INSERT zdt_dailyplan FROM TABLE @lt_dailyplan.
              ENDIF.

              " ---------- Build MONTHLY plan rows (PeriodType = 'M') ----------
              " Same pivoting approach as the daily block above, but for
              " items flagged as monthly buckets (periodtype = 'M'), which
              " collapse into a single row with one column per month (1-12)
              LOOP AT ls_plnd_indpndnt_req-to_plndindeprqmtitem-results INTO DATA(ls_itemdata_m) WHERE periodtype = `M`.
                APPEND ls_itemdata_m TO lt_monthly_items.
                CLEAR ls_itemdata_m.
              ENDLOOP.

              IF lt_monthly_items IS NOT INITIAL.
                lv_serial_m += 1.

                " Initialize the single wide monthly row, again deriving
                " shared values (UOM, year) from the first monthly item
                DATA(ls_month_row) = VALUE zdt_monthplan(
                  headerid            = lv_headerid
                  childid             = cl_system_uuid=>create_uuid_x16_static( )
                  serialno1           = lv_serial_m
                  version1            = ls_plnd_indpndnt_req-plndindeprqmtversion
                  versionactive1      = ls_plnd_indpndnt_req-plndindeprqmtversion
                  uom1                = lt_monthly_items[ 1 ]-unitofmeasure
                  updatedversion1     = ls_plnd_indpndnt_req-plndindeprqmtversion
                  updatedversiondate1 = sy-datum
                  year1               = lt_monthly_items[ 1 ]-plndindeprqmtperiod(4)
                  createdat           = lv_timestamp
                  createdby           = lv_user
                  lastchangedby       = lv_user
                  lastchangedat       = lv_timestamp
                ).

                " Pivot each monthly item's quantity into the matching
                " month1..month12 column based on the month portion
                " (positions 5-6) of its YYYYMMDD period value
                LOOP AT lt_monthly_items INTO DATA(ls_monthlydata).
                  lv_month_num = ls_monthlydata-plndindeprqmtperiod+4(2).

                  CASE lv_month_num.
                    WHEN 1.  ls_month_row-month1  = ls_monthlydata-plannedquantity.
                    WHEN 2.  ls_month_row-month2  = ls_monthlydata-plannedquantity.
                    WHEN 3.  ls_month_row-month3  = ls_monthlydata-plannedquantity.
                    WHEN 4.  ls_month_row-month4  = ls_monthlydata-plannedquantity.
                    WHEN 5.  ls_month_row-month5  = ls_monthlydata-plannedquantity.
                    WHEN 6.  ls_month_row-month6  = ls_monthlydata-plannedquantity.
                    WHEN 7.  ls_month_row-month7  = ls_monthlydata-plannedquantity.
                    WHEN 8.  ls_month_row-month8  = ls_monthlydata-plannedquantity.
                    WHEN 9.  ls_month_row-month9  = ls_monthlydata-plannedquantity.
                    WHEN 10. ls_month_row-month10 = ls_monthlydata-plannedquantity.
                    WHEN 11. ls_month_row-month11 = ls_monthlydata-plannedquantity.
                    WHEN 12. ls_month_row-month12 = ls_monthlydata-plannedquantity.
                  ENDCASE.
                ENDLOOP.

                " Persist the single pivoted monthly row for this PIR
                APPEND ls_month_row TO lt_montlyplan.
                INSERT zdt_monthplan FROM TABLE @lt_montlyplan.
              ENDIF.

            ENDIF.
            " Set HTTP response status to 201 (Created)
            response->set_status( i_code = 201 ).

            lv_pir_number = |PIR created successfully. { lv_pir_number }|.

            " Return success message with PIR details
            response->set_text( lv_pir_number ).
          ELSE.
            " Commit failed - process error messages at header level
            " Handle COMMIT ENTITIES Failures - Header Level Errors
            LOOP AT ls_save_reported-plannedindependentrequirement
                 INTO DATA(ls_header_msg).
              " Check if this record has an error message
              IF ls_header_msg-%msg IS NOT INITIAL.
                TRY.
                    " Extract the error message text from the message object
                    lv_msg_text = ls_header_msg-%msg->if_message~get_text( ).
                    " Clean up the message - remove & characters and add labels
                    lv_formatted_msg = format_error_message( lv_msg_text ).
                  CATCH cx_root.
                    " If message extraction fails, use generic message
                    lv_formatted_msg = 'Error occurred'.
                ENDTRY.
                " Accumulate error messages with line breaks
                lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
              ENDIF.
            ENDLOOP.

            " Set HTTP response status to 400 (Bad Request)
            response->set_status( i_code = 400 ).
            " Return accumulated error messages to client
            response->set_text( lv_error_msg ).
          ENDIF.
        ELSE.
          " MODIFY ENTITIES failed - process error messages at header and item levels
          " Handle MODIFY ENTITIES Failures - Header Level Errors
          LOOP AT ls_reported-plannedindependentrequirement
               INTO DATA(ls_mod_header_msg).
            " Check if this record has an error message
            IF ls_mod_header_msg-%msg IS NOT INITIAL.
              TRY.
                  " Extract the error message text
                  lv_msg_text = ls_mod_header_msg-%msg->if_message~get_text( ).
                  " Clean up the message - remove & characters and add labels
                  lv_formatted_msg = format_error_message( lv_msg_text ).
                CATCH cx_root.
                  " If message extraction fails, use generic message
                  lv_formatted_msg = 'Error occurred'.
              ENDTRY.
              " Accumulate error messages with line breaks
              lv_error_msg = |{ lv_error_msg }Header Error:{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          " Handle MODIFY ENTITIES Failures - Item Level Errors
          LOOP AT ls_reported-plannedindependentrqmtitem
               INTO DATA(ls_item_msg).
            " Check if this item has an error message
            IF ls_item_msg-%msg IS NOT INITIAL.
              TRY.
                  " Extract the error message text
                  lv_msg_text = ls_item_msg-%msg->if_message~get_text( ).
                  " Clean up the message - remove & characters and add labels
                  lv_formatted_msg = format_error_message( lv_msg_text ).
                CATCH cx_root.
                  " If message extraction fails, use generic message
                  lv_formatted_msg = 'Error occurred'.
              ENDTRY.
              " Get period label - convert YYYYMMDD to readable format
              " This helps users identify which item caused the error
              DATA(lv_period_label) = convert_period_to_label( CONV string( ls_item_msg-plndindeprqmtperiod ) ).
              " Accumulate error messages with period information and line breaks
              lv_error_msg = |{ lv_error_msg }Item Error (Period: { lv_period_label }):{ cl_abap_char_utilities=>newline }{ lv_formatted_msg }{ cl_abap_char_utilities=>newline }|.
            ENDIF.
          ENDLOOP.

          " Set HTTP response status to 400 (Bad Request)
          response->set_status( i_code = 400 ).
          " Return accumulated error messages to client
          response->set_text( lv_error_msg ).
        ENDIF.
      CATCH cx_root INTO DATA(lx_error).
        " Catch-all exception handler for unexpected errors
        " Examples: JSON parsing errors, network errors, system failures

        " Set HTTP response status to 500 (Internal Server Error)
        response->set_status( i_code = 500 ).
        " Return the exception text to client
        response->set_text( lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.


  METHOD format_error_message.
    "======================================================================
    " METHOD: format_error_message
    "======================================================================
    " PURPOSE:
    "   Cleans and translates technical error messages for end-user display
    "   by:
    "   1. Removing special characters (& ampersands)
    "   2. Replacing technical field names with user-friendly labels
    "   3. Correcting spelling errors in system messages
    "
    " PARAMETERS:
    "   iv_message:   Raw error message from SAP system (e.g., from validation)
    "
    " RETURNS:
    "   rv_formatted: Cleaned message with translated labels
    "
    " EXAMPLES:
    "   Input:  "Field matnr & werks allready exists"
    "   Output: "Field Product Plant already exists"
    "======================================================================
    DATA: lv_cleaned TYPE string,
          lv_result  TYPE string.

    " Remove all & characters that are used as placeholders in SAP messages
    lv_cleaned = iv_message.
    REPLACE ALL OCCURRENCES OF '&' IN lv_cleaned WITH ''.

    " Replace technical field names with user-friendly labels
    lv_result = lv_cleaned.

    " Field name translations
    " Replace SAP abbreviations with descriptive names for end users
    REPLACE ALL OCCURRENCES OF 'matnr' IN lv_result WITH 'Product'.
    REPLACE ALL OCCURRENCES OF 'werks' IN lv_result WITH 'Plant'.
    REPLACE ALL OCCURRENCES OF 'bedae' IN lv_result WITH 'Requirement Plan'.
    REPLACE ALL OCCURRENCES OF 'versb' IN lv_result WITH 'Version'.
    REPLACE ALL OCCURRENCES OF 'periodtype' IN lv_result WITH 'Period Type'.
    REPLACE ALL OCCURRENCES OF 'plannedquantity' IN lv_result WITH 'Planned Quantity'.
    REPLACE ALL OCCURRENCES OF 'plndindeprqmtperiod' IN lv_result WITH 'Period'.
    REPLACE ALL OCCURRENCES OF 'plndindeprqmtversion' IN lv_result WITH 'PIR Version'.

    " Error message translations - Correct spelling errors
    REPLACE ALL OCCURRENCES OF 'allready exists' IN lv_result WITH 'already exists'.

    " Return the fully formatted and cleaned message
    rv_formatted = lv_result.
  ENDMETHOD.


  METHOD convert_period_to_label.
    "======================================================================
    " METHOD: convert_period_to_label
    "======================================================================
    " PURPOSE:
    "   Converts period date from internal format (YYYYMMDD) to a
    "   human-readable format (DD.MM.YYYY) suitable for display in
    "   error messages and logs.
    "
    " PARAMETERS:
    "   iv_period:   Input period in YYYYMMDD format (8 characters)
    "               Example: '20240115' represents January 15, 2024
    "
    " RETURNS:
    "   rv_label:    Formatted period as DD.MM.YYYY
    "               Example: '15.01.2024'
    "               If input is not valid 8-char format, returns original
    "
    " EXAMPLES:
    "   Input:  '20240115'  -> Output: '15.01.2024'
    "   Input:  '20231231'  -> Output: '31.12.2023'
    "   Input:  '202412'    -> Output: '202412' (returned as-is, invalid length)
    "======================================================================


    " Convert period format YYYYMMDD to readable format DD.MM.YYYY
    DATA: lv_year  TYPE string,
          lv_month TYPE string,
          lv_day   TYPE string.

    " Check if the input is exactly 8 characters (valid YYYYMMDD format)
    IF strlen( iv_period ) = 8.
      " Extract year (characters 1-4)
      lv_year = iv_period(4).
      " Extract month (characters 5-6, starting at position 4)
      lv_month = iv_period+4(2).
      " Extract day (characters 7-8, starting at position 6)
      lv_day = iv_period+6(2).
      " Format and return as DD.MM.YYYY
      rv_label = |{ lv_day }.{ lv_month }.{ lv_year }|.
    ELSE.
      " If input is not 8 characters, return it unchanged
      " This prevents errors when period format is unexpected
      rv_label = iv_period.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
