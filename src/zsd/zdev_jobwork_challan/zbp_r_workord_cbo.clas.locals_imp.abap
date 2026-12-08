*CLASS lhc_zr_workord_cbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
*    METHODS:
*      get_global_authorizations FOR GLOBAL AUTHORIZATION
*        IMPORTING
*        REQUEST requested_authorizations FOR zrworkordcbo
*        RESULT result,
*      uploadexcel FOR MODIFY
*       keys FOR ACTION zrworkordcbo~uploadexcel.
*ENDCLASS.
*
*CLASS lhc_zr_workord_cbo IMPLEMENTATION.
*
*  METHOD get_global_authorizations.
*    result-%create = COND #(
*      WHEN requested_authorizations-%create = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    result-%update = COND #(
*      WHEN requested_authorizations-%update = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    result-%delete = COND #(
*      WHEN requested_authorizations-%delete = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*  ENDMETHOD.
*
*  METHOD uploadexcel.
*
*    DATA lv_file_content TYPE xstring.
*
*    TYPES:
*      BEGIN OF ty_excel_row,
*        servicematerial     TYPE string,
*        nonvaluatedmaterial TYPE string,
*        plant               TYPE string,
*        workorderno         TYPE string,
*        workorderdate       TYPE string,
*        workvalidfrom       TYPE string,
*        workvalidto         TYPE string,
*      END OF ty_excel_row.
*
*    DATA lt_sheet_data TYPE STANDARD TABLE OF ty_excel_row.
*    DATA lt_create     TYPE TABLE FOR CREATE zr_workord_cbo.
*
*    lv_file_content = VALUE #( keys[ 1 ]-%param-_streamproperties-streamproperty OPTIONAL ).
*
*    IF lv_file_content IS INITIAL.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zrworkordcbo.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-error
*                                text     = 'Excel file payload is empty. Please select a valid document.' )
*                     ) TO reported-zrworkordcbo.
*      RETURN.
*    ENDIF.
*
*    DATA(lo_document)  = xco_cp_xlsx=>document->for_file_content( lv_file_content )->read_access( ).
*    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).
*
*    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
*      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
*      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'G' )
*      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
*      )->get_pattern( ).
*
*    lo_worksheet->select( o_sel_pattern
*      )->row_stream(
*      )->operation->write_to( REF #( lt_sheet_data )
*      )->set_value_transformation(
*          xco_cp_xlsx_read_access=>value_transformation->string_value
*      )->execute( ).
*
*    IF lt_sheet_data IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_cid) = 0.
*    LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<row>).
*
*      IF <row>-workorderno IS INITIAL.
*        CONTINUE.
*      ENDIF.
*
*      lv_cid += 1.
*
*      " Excel gives dates as DD/MM/YYYY strings -- rearrange to YYYYMMDD for DATS fields.
*      " Adjust this parsing if your actual sheet uses a different date format/locale.
*      DATA(lv_wo_date)   = COND d( WHEN strlen( <row>-workorderdate ) = 10
*                                    THEN |{ <row>-workorderdate+6(4) }{ <row>-workorderdate+3(2) }{ <row>-workorderdate(2) }| ).
*      DATA(lv_valid_from) = COND d( WHEN strlen( <row>-workvalidfrom ) = 10
*                                     THEN |{ <row>-workvalidfrom+6(4) }{ <row>-workvalidfrom+3(2) }{ <row>-workvalidfrom(2) }| ).
*      DATA(lv_valid_to)   = COND d( WHEN strlen( <row>-workvalidto ) = 10
*                                     THEN |{ <row>-workvalidto+6(4) }{ <row>-workvalidto+3(2) }{ <row>-workvalidto(2) }| ).
*
*      APPEND VALUE #(
*        %cid                = |CREATE_{ lv_cid }|
*        ServiceMaterial     = <row>-servicematerial
*        NonValuatedMaterial = <row>-nonvaluatedmaterial
*        Plant               = <row>-plant
*        WorkOrderNo         = <row>-workorderno
*        WorkOrderDate       = lv_wo_date
*        Workvalidfrom       = lv_valid_from
*        Workvalidto         = lv_valid_to
*        %control-ServiceMaterial     = if_abap_behv=>mk-on
*        %control-NonValuatedMaterial = if_abap_behv=>mk-on
*        %control-Plant                = if_abap_behv=>mk-on
*        %control-WorkOrderNo          = if_abap_behv=>mk-on
*        %control-WorkOrderDate        = if_abap_behv=>mk-on
*        %control-Workvalidfrom        = if_abap_behv=>mk-on
*        %control-Workvalidto          = if_abap_behv=>mk-on
*      ) TO lt_create.
*    ENDLOOP.
*
*    IF lt_create IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    MODIFY ENTITIES OF zr_workord_cbo IN LOCAL MODE
*      ENTITY zrworkordcbo
*      CREATE FIELDS ( ServiceMaterial NonValuatedMaterial Plant
*                       WorkOrderNo WorkOrderDate Workvalidfrom Workvalidto )
*      WITH lt_create
*      MAPPED   DATA(ls_create_mapped)
*      FAILED   DATA(ls_create_failed)
*      REPORTED DATA(ls_create_reported).
*
*    mapped-zrworkordcbo   = CORRESPONDING #( ls_create_mapped-zrworkordcbo ).
*    failed-zrworkordcbo   = CORRESPONDING #( ls_create_failed-zrworkordcbo ).
*    reported-zrworkordcbo = CORRESPONDING #( ls_create_reported-zrworkordcbo ).
*
*    IF ls_create_failed-zrworkordcbo IS INITIAL.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-success
*                                text     = |Successfully imported { lines( lt_create ) } work order records.| )
*                     ) TO reported-zrworkordcbo.
*    ENDIF.
*
*  ENDMETHOD.
*
*ENDCLASS.

** testing 1

*CLASS lhc_zr_workord_cbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
*    METHODS:
*      get_global_authorizations FOR GLOBAL AUTHORIZATION
*        IMPORTING
*        REQUEST requested_authorizations FOR zrworkordcbo
*        RESULT result,
*      uploadexcel FOR MODIFY
*       keys FOR ACTION zrworkordcbo~uploadexcel,
*      parse_mdy_date
*        IMPORTING iv_value      TYPE string
*        RETURNING VALUE(rv_dat) TYPE d.
*ENDCLASS.
*
*CLASS lhc_zr_workord_cbo IMPLEMENTATION.
*
*  METHOD get_global_authorizations.
*    result-%create = COND #(
*      WHEN requested_authorizations-%create = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    result-%update = COND #(
*      WHEN requested_authorizations-%update = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    result-%delete = COND #(
*      WHEN requested_authorizations-%delete = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*  ENDMETHOD.
*
*  METHOD parse_mdy_date.
*
*    CLEAR rv_dat.
*
*    IF iv_value IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    SPLIT iv_value AT '/' INTO DATA(lv_mm) DATA(lv_dd) DATA(lv_yyyy).
*
*    IF lv_mm IS INITIAL OR lv_dd IS INITIAL OR lv_yyyy IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_mm2) = COND string( WHEN strlen( lv_mm ) = 1 THEN |0{ lv_mm }| ELSE lv_mm ).
*    DATA(lv_dd2) = COND string( WHEN strlen( lv_dd ) = 1 THEN |0{ lv_dd }| ELSE lv_dd ).
*
*    TRY.
*        rv_dat = CONV d( |{ lv_yyyy }{ lv_mm2 }{ lv_dd2 }| ).
*      CATCH cx_sy_conversion_no_number.
*        CLEAR rv_dat.
*    ENDTRY.
*
*  ENDMETHOD.
*
*  METHOD uploadexcel.
*
*    DATA lv_file_content TYPE xstring.
*
*    TYPES:
*      BEGIN OF ty_excel_row,
*        servicematerial     TYPE string,
*        nonvaluatedmaterial TYPE string,
*        plant               TYPE string,
*        workorderno         TYPE string,
*        workorderdate       TYPE string,
*        workvalidfrom       TYPE string,
*        workvalidto         TYPE string,
*      END OF ty_excel_row.
*
*    DATA lt_sheet_data TYPE STANDARD TABLE OF ty_excel_row.
*    DATA lt_create     TYPE TABLE FOR CREATE zr_workord_cbo.
*
*    lv_file_content = VALUE #( keys[ 1 ]-%param-_streamproperties-streamproperty OPTIONAL ).
*
*    IF lv_file_content IS INITIAL.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zrworkordcbo.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-error
*                                text     = 'Excel file payload is empty. Please select a valid document.' )
*                     ) TO reported-zrworkordcbo.
*      RETURN.
*    ENDIF.
*
*    DATA(lo_document)  = xco_cp_xlsx=>document->for_file_content( lv_file_content )->read_access( ).
*    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).
*
*    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
*      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
*      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'G' )
*      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
*      )->get_pattern( ).
*
*    lo_worksheet->select( o_sel_pattern
*      )->row_stream(
*      )->operation->write_to( REF #( lt_sheet_data )
*      )->set_value_transformation(
*          xco_cp_xlsx_read_access=>value_transformation->string_value
*      )->execute( ).
*
*    IF lt_sheet_data IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_cid) = 0.
*    LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<row>).
*
*      IF <row>-workorderno IS INITIAL.
*        CONTINUE.
*      ENDIF.
*
*      lv_cid += 1.
*
*      DATA(lv_wo_date)    = parse_mdy_date( <row>-workorderdate ).
*      DATA(lv_valid_from) = parse_mdy_date( <row>-workvalidfrom ).
*      DATA(lv_valid_to)   = parse_mdy_date( <row>-workvalidto ).
*
*      APPEND VALUE #(
*        %cid                = |CREATE_{ lv_cid }|
*        ServiceMaterial     = <row>-servicematerial
*        NonValuatedMaterial = <row>-nonvaluatedmaterial
*        Plant               = <row>-plant
*        WorkOrderNo         = <row>-workorderno
*        WorkOrderDate       = lv_wo_date
*        Workvalidfrom       = lv_valid_from
*        Workvalidto         = lv_valid_to
*        %control-ServiceMaterial     = if_abap_behv=>mk-on
*        %control-NonValuatedMaterial = if_abap_behv=>mk-on
*        %control-Plant                = if_abap_behv=>mk-on
*        %control-WorkOrderNo          = if_abap_behv=>mk-on
*        %control-WorkOrderDate        = if_abap_behv=>mk-on
*        %control-Workvalidfrom        = if_abap_behv=>mk-on
*        %control-Workvalidto          = if_abap_behv=>mk-on
*      ) TO lt_create.
*    ENDLOOP.
*
*    IF lt_create IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    MODIFY ENTITIES OF zr_workord_cbo IN LOCAL MODE
*      ENTITY zrworkordcbo
*      CREATE FIELDS ( ServiceMaterial NonValuatedMaterial Plant
*                       WorkOrderNo WorkOrderDate Workvalidfrom Workvalidto )
*      WITH lt_create
*      MAPPED   DATA(ls_create_mapped)
*      FAILED   DATA(ls_create_failed)
*      REPORTED DATA(ls_create_reported).
*
*    mapped-zrworkordcbo   = CORRESPONDING #( ls_create_mapped-zrworkordcbo ).
*    failed-zrworkordcbo   = CORRESPONDING #( ls_create_failed-zrworkordcbo ).
*    reported-zrworkordcbo = CORRESPONDING #( ls_create_reported-zrworkordcbo ).
*
*    IF ls_create_failed-zrworkordcbo IS INITIAL.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-success
*                                text     = |Successfully imported { lines( lt_create ) } work order records.| )
*                     ) TO reported-zrworkordcbo.
*    ENDIF.
*
*  ENDMETHOD.
*
*ENDCLASS.

** testing 2

*CLASS lhc_zr_workord_cbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
*  PRIVATE SECTION.
*    METHODS:
*      get_global_authorizations FOR GLOBAL AUTHORIZATION
*        IMPORTING
*        REQUEST requested_authorizations FOR zrworkordcbo
*        RESULT result,
*      uploadexcel FOR MODIFY
*       keys FOR ACTION zrworkordcbo~uploadexcel,
*      parse_ddmmyyyy_date
*        IMPORTING iv_value      TYPE string
*        RETURNING VALUE(rv_dat) TYPE d.
*ENDCLASS.
*
*CLASS lhc_zr_workord_cbo IMPLEMENTATION.
*
*  METHOD get_global_authorizations.
*    result-%create = COND #(
*      WHEN requested_authorizations-%create = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    result-%update = COND #(
*      WHEN requested_authorizations-%update = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*    result-%delete = COND #(
*      WHEN requested_authorizations-%delete = if_abap_behv=>mk-on
*      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
*  ENDMETHOD.
*
*  METHOD parse_ddmmyyyy_date.
*
*    CLEAR rv_dat.
*
*    IF iv_value IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    SPLIT iv_value AT '.' INTO DATA(lv_dd) DATA(lv_mm) DATA(lv_yyyy).
*
*    IF lv_dd IS INITIAL OR lv_mm IS INITIAL OR lv_yyyy IS INITIAL.
*      RETURN.
*    ENDIF.
*
*    IF strlen( lv_yyyy ) <> 4.
*      RETURN.   " reject anything that isn't a proper 4-digit year
*    ENDIF.
*
*    DATA(lv_dd2) = COND string( WHEN strlen( lv_dd ) = 1 THEN |0{ lv_dd }| ELSE lv_dd ).
*    DATA(lv_mm2) = COND string( WHEN strlen( lv_mm ) = 1 THEN |0{ lv_mm }| ELSE lv_mm ).
*
*    TRY.
*        rv_dat = CONV d( |{ lv_yyyy }{ lv_mm2 }{ lv_dd2 }| ).
*      CATCH cx_sy_conversion_no_number.
*        CLEAR rv_dat.
*    ENDTRY.
*
*  ENDMETHOD.
*
*  METHOD uploadexcel.
*
*    DATA lv_file_content TYPE xstring.
*
*    TYPES:
*      BEGIN OF ty_excel_row,
*        servicematerial     TYPE string,
*        nonvaluatedmaterial TYPE string,
*        plant               TYPE string,
*        workorderno         TYPE string,
*        workorderdate       TYPE string,
*        workvalidfrom       TYPE string,
*        workvalidto         TYPE string,
*      END OF ty_excel_row.
*
*    DATA lt_sheet_data  TYPE STANDARD TABLE OF ty_excel_row.
*    DATA lt_create      TYPE TABLE FOR CREATE zr_workord_cbo.
*    DATA lv_row_no      TYPE i.
*    DATA lv_error_count TYPE i.
*    DATA lv_ok_count    TYPE i.
*
*    lv_file_content = VALUE #( keys[ 1 ]-%param-_streamproperties-streamproperty OPTIONAL ).
*
*    IF lv_file_content IS INITIAL.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zrworkordcbo.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-error
*                                text     = 'Excel file payload is empty. Please select a valid document.' )
*                     ) TO reported-zrworkordcbo.
*      RETURN.
*    ENDIF.
*
*    DATA(lo_document)  = xco_cp_xlsx=>document->for_file_content( lv_file_content )->read_access( ).
*    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).
*
*    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
*      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
*      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'G' )
*      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
*      )->get_pattern( ).
*
*    lo_worksheet->select( o_sel_pattern
*      )->row_stream(
*      )->operation->write_to( REF #( lt_sheet_data )
*      )->set_value_transformation(
*          xco_cp_xlsx_read_access=>value_transformation->string_value
*      )->execute( ).
*
*    IF lt_sheet_data IS INITIAL.
*      APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                       %msg = new_message_with_text(
*                                severity = if_abap_behv_message=>severity-error
*                                text     = 'No data rows were found in the uploaded Excel file.' )
*                     ) TO reported-zrworkordcbo.
*      RETURN.
*    ENDIF.
*
*    DATA(lv_cid) = 0.
*    LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<row>).
*
*      lv_row_no += 1.
*      DATA(lv_excel_row) = lv_row_no + 1.  " +1 to report the actual Excel row number (header = row 1)
*
*      " Skip rows that are completely blank -- trailing empty rows in the sheet, not real data
*      IF <row>-servicematerial IS INITIAL AND <row>-nonvaluatedmaterial IS INITIAL
*         AND <row>-plant IS INITIAL AND <row>-workorderno IS INITIAL
*         AND <row>-workorderdate IS INITIAL AND <row>-workvalidfrom IS INITIAL
*         AND <row>-workvalidto IS INITIAL.
*        CONTINUE.
*      ENDIF.
*
*      DATA(lt_row_errors) = VALUE string_table( ).
*
*      " ---- Mandatory field checks ----
*      IF <row>-workorderno IS INITIAL.
*        APPEND 'Work Order No is missing' TO lt_row_errors.
*      ENDIF.
*
*      IF <row>-plant IS INITIAL.
*        APPEND 'Plant is missing' TO lt_row_errors.
*      ENDIF.
*
*      IF <row>-servicematerial IS INITIAL AND <row>-nonvaluatedmaterial IS INITIAL.
*        APPEND 'Either Service Material or Non-Valuated Material must be provided' TO lt_row_errors.
*      ENDIF.
*
*      " ---- Date parsing / validity checks (strict DD/MM/YYYY) ----
*      DATA(lv_wo_date)    = parse_ddmmyyyy_date( <row>-workorderdate ).
*      DATA(lv_valid_from) = parse_ddmmyyyy_date( <row>-workvalidfrom ).
*      DATA(lv_valid_to)   = parse_ddmmyyyy_date( <row>-workvalidto ).
*
*      IF <row>-workorderdate IS NOT INITIAL AND lv_wo_date IS INITIAL.
*        APPEND |Work Order Date '{ <row>-workorderdate }' is not a valid DD/MM/YYYY date| TO lt_row_errors.
*      ENDIF.
*
*      IF <row>-workvalidfrom IS NOT INITIAL AND lv_valid_from IS INITIAL.
*        APPEND |Valid From '{ <row>-workvalidfrom }' is not a valid DD/MM/YYYY date| TO lt_row_errors.
*      ENDIF.
*
*      IF <row>-workvalidto IS NOT INITIAL AND lv_valid_to IS INITIAL.
*        APPEND |Valid To '{ <row>-workvalidto }' is not a valid DD/MM/YYYY date| TO lt_row_errors.
*      ENDIF.
*
*      IF lv_valid_from IS NOT INITIAL AND lv_valid_to IS NOT INITIAL AND lv_valid_from > lv_valid_to.
*        APPEND 'Valid From must not be after Valid To' TO lt_row_errors.
*      ENDIF.
*
*      " ---- Report and skip the row if anything failed ----
*      IF lt_row_errors IS NOT INITIAL.
*        lv_error_count += 1.
*        LOOP AT lt_row_errors INTO DATA(lv_err_text).
*          APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                           %msg = new_message_with_text(
*                                    severity = if_abap_behv_message=>severity-error
*                                    text     = |Row { lv_excel_row }: { lv_err_text }| )
*                         ) TO reported-zrworkordcbo.
*        ENDLOOP.
*        CONTINUE.
*      ENDIF.
*
*      lv_ok_count += 1.
*      lv_cid += 1.
*
*      APPEND VALUE #(
*        %cid                = |CREATE_{ lv_cid }|
*        ServiceMaterial     = <row>-servicematerial
*        NonValuatedMaterial = <row>-nonvaluatedmaterial
*        Plant               = <row>-plant
*        WorkOrderNo         = <row>-workorderno
*        WorkOrderDate       = lv_wo_date
*        Workvalidfrom       = lv_valid_from
*        Workvalidto         = lv_valid_to
*        %control-ServiceMaterial     = if_abap_behv=>mk-on
*        %control-NonValuatedMaterial = if_abap_behv=>mk-on
*        %control-Plant                = if_abap_behv=>mk-on
*        %control-WorkOrderNo          = if_abap_behv=>mk-on
*        %control-WorkOrderDate        = if_abap_behv=>mk-on
*        %control-Workvalidfrom        = if_abap_behv=>mk-on
*        %control-Workvalidto          = if_abap_behv=>mk-on
*      ) TO lt_create.
*    ENDLOOP.
*
*    IF lt_create IS NOT INITIAL.
*
*      MODIFY ENTITIES OF zr_workord_cbo IN LOCAL MODE
*        ENTITY zrworkordcbo
*        CREATE FIELDS ( ServiceMaterial NonValuatedMaterial Plant
*                         WorkOrderNo WorkOrderDate Workvalidfrom Workvalidto )
*        WITH lt_create
*        MAPPED   DATA(ls_create_mapped)
*        FAILED   DATA(ls_create_failed)
*        REPORTED DATA(ls_create_reported).
*
*      mapped-zrworkordcbo   = CORRESPONDING #( ls_create_mapped-zrworkordcbo ).
*      failed-zrworkordcbo   = CORRESPONDING #( BASE ( failed-zrworkordcbo )   ls_create_failed-zrworkordcbo ).
*      reported-zrworkordcbo = CORRESPONDING #( BASE ( reported-zrworkordcbo ) ls_create_reported-zrworkordcbo ).
*
*      lv_ok_count = lv_ok_count - lines( ls_create_failed-zrworkordcbo ).
*
*    ENDIF.
*
*    " ---- Final summary message ----
*    APPEND VALUE #( %cid = keys[ 1 ]-%cid
*                     %msg = new_message_with_text(
*                              severity = COND #( WHEN lv_error_count = 0 THEN if_abap_behv_message=>severity-success
*                                                  ELSE if_abap_behv_message=>severity-warning )
*                              text     = |Upload finished: { lv_ok_count } record(s) created, { lv_error_count } row(s) skipped due to errors.| )
*                   ) TO reported-zrworkordcbo.
*
*  ENDMETHOD.
*
*ENDCLASS.

*Testing 3

CLASS lhc_zr_workord_cbo DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING
        REQUEST requested_authorizations FOR zrworkordcbo
        RESULT result,
      uploadexcel FOR MODIFY
       keys FOR ACTION zrworkordcbo~uploadexcel,
      parse_ddmmyyyy_date
        IMPORTING iv_value      TYPE string
        RETURNING VALUE(rv_dat) TYPE d.
ENDCLASS.

CLASS lhc_zr_workord_cbo IMPLEMENTATION.

  METHOD get_global_authorizations.
    result-%create = COND #(
      WHEN requested_authorizations-%create = if_abap_behv=>mk-on
      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
    result-%update = COND #(
      WHEN requested_authorizations-%update = if_abap_behv=>mk-on
      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
    result-%delete = COND #(
      WHEN requested_authorizations-%delete = if_abap_behv=>mk-on
      THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
  ENDMETHOD.

  METHOD parse_ddmmyyyy_date.

    CLEAR rv_dat.

    IF iv_value IS INITIAL.
      RETURN.
    ENDIF.

    SPLIT iv_value AT '.' INTO DATA(lv_dd) DATA(lv_mm) DATA(lv_yyyy).

    IF lv_dd IS INITIAL OR lv_mm IS INITIAL OR lv_yyyy IS INITIAL.
      RETURN.
    ENDIF.

    IF strlen( lv_yyyy ) <> 4.
      RETURN.
    ENDIF.

    DATA(lv_dd2) = COND string( WHEN strlen( lv_dd ) = 1 THEN |0{ lv_dd }| ELSE lv_dd ).
    DATA(lv_mm2) = COND string( WHEN strlen( lv_mm ) = 1 THEN |0{ lv_mm }| ELSE lv_mm ).

    TRY.
        rv_dat = CONV d( |{ lv_yyyy }{ lv_mm2 }{ lv_dd2 }| ).
      CATCH cx_sy_conversion_no_number.
        CLEAR rv_dat.
    ENDTRY.

  ENDMETHOD.

  METHOD uploadexcel.

    DATA lv_file_content TYPE xstring.

    TYPES:
      BEGIN OF ty_excel_row,
        uuid                 TYPE string,
        servicematerial      TYPE string,
        nonvaluatedmaterial  TYPE string,
        plant                TYPE string,
        workorderno          TYPE string,
        workorderdate        TYPE string,
        workvalidfrom        TYPE string,
        workvalidto          TYPE string,
      END OF ty_excel_row.

    DATA lt_sheet_data  TYPE STANDARD TABLE OF ty_excel_row.
    DATA lt_header_row  TYPE STANDARD TABLE OF ty_excel_row.
    DATA lt_create      TYPE TABLE FOR CREATE zr_workord_cbo.
    DATA lv_row_no      TYPE i.
    DATA lv_error_count TYPE i.
    DATA lv_ok_count    TYPE i.
    DATA lv_skip_count  TYPE i.

    lv_file_content = VALUE #( keys[ 1 ]-%param-_streamproperties-streamproperty OPTIONAL ).

    IF lv_file_content IS INITIAL.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                       %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zrworkordcbo.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                       %msg = new_message_with_text(
                                severity = if_abap_behv_message=>severity-error
                                text     = 'Excel file payload is empty. Please select a valid document.' )
                     ) TO reported-zrworkordcbo.
      RETURN.
    ENDIF.

    DATA(lo_document)  = xco_cp_xlsx=>document->for_file_content( lv_file_content )->read_access( ).
    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).

    " ---- Validate header row: A=UUID, B=ServiceMaterial ... H=Workvalidto ----
    DATA(o_header_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'H' )
      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
      )->to_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
      )->get_pattern( ).

    lo_worksheet->select( o_header_pattern
      )->row_stream(
      )->operation->write_to( REF #( lt_header_row )
      )->set_value_transformation(
          xco_cp_xlsx_read_access=>value_transformation->string_value
      )->execute( ).

    DATA(ls_header) = VALUE #( lt_header_row[ 1 ] OPTIONAL ).

    IF ls_header-uuid                <> 'UUID'                OR
       ls_header-servicematerial     <> 'ServiceMaterial'     OR
       ls_header-nonvaluatedmaterial <> 'NonValuatedMaterial' OR
       ls_header-plant               <> 'Plant'               OR
       ls_header-workorderno         <> 'WorkOrderNo'         OR
       ls_header-workorderdate       <> 'WorkOrderDate'       OR
       ls_header-workvalidfrom       <> 'Workvalidfrom'       OR
       ls_header-workvalidto         <> 'Workvalidto'.

      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                       %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zrworkordcbo.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                       %msg = new_message_with_text(
                                severity = if_abap_behv_message=>severity-error
                                text     = 'Column layout is incorrect. Columns A-H must be exactly: ' &&
                                           'UUID, ServiceMaterial, NonValuatedMaterial, Plant, WorkOrderNo, ' &&
                                           'WorkOrderDate, Workvalidfrom, Workvalidto - matching the exported file layout.' )
                     ) TO reported-zrworkordcbo.
      RETURN.
    ENDIF.

    " ---- Headers confirmed correct -- now read the actual data rows ----
    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'H' )
      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 2 )
      )->get_pattern( ).

    lo_worksheet->select( o_sel_pattern
      )->row_stream(
      )->operation->write_to( REF #( lt_sheet_data )
      )->set_value_transformation(
          xco_cp_xlsx_read_access=>value_transformation->string_value
      )->execute( ).

    IF lt_sheet_data IS INITIAL.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                       %msg = new_message_with_text(
                                severity = if_abap_behv_message=>severity-error
                                text     = 'No data rows were found in the uploaded Excel file.' )
                     ) TO reported-zrworkordcbo.
      RETURN.
    ENDIF.

    DATA(lv_cid) = 0.
    LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<row>).

      lv_row_no += 1.
      DATA(lv_excel_row) = lv_row_no + 1.

      " Skip rows that already have a UUID -- these already exist in the DB (from the export),
      " so re-creating them would produce duplicates. Only blank-UUID rows are new.
      IF <row>-uuid IS NOT INITIAL.
        lv_skip_count += 1.
        CONTINUE.
      ENDIF.

      " Skip rows that are completely blank -- trailing empty rows, not real data
      IF <row>-servicematerial IS INITIAL AND <row>-nonvaluatedmaterial IS INITIAL
         AND <row>-plant IS INITIAL AND <row>-workorderno IS INITIAL
         AND <row>-workorderdate IS INITIAL AND <row>-workvalidfrom IS INITIAL
         AND <row>-workvalidto IS INITIAL.
        CONTINUE.
      ENDIF.

      DATA(lt_row_errors) = VALUE string_table( ).

      IF <row>-workorderno IS INITIAL.
        APPEND 'Work Order No is missing' TO lt_row_errors.
      ENDIF.

      IF <row>-plant IS INITIAL.
        APPEND 'Plant is missing' TO lt_row_errors.
      ENDIF.

      IF <row>-servicematerial IS INITIAL AND <row>-nonvaluatedmaterial IS INITIAL.
        APPEND 'Either Service Material or Non-Valuated Material must be provided' TO lt_row_errors.
      ENDIF.

      DATA(lv_wo_date)    = parse_ddmmyyyy_date( <row>-workorderdate ).
      DATA(lv_valid_from) = parse_ddmmyyyy_date( <row>-workvalidfrom ).
      DATA(lv_valid_to)   = parse_ddmmyyyy_date( <row>-workvalidto ).

      IF <row>-workorderdate IS NOT INITIAL AND lv_wo_date IS INITIAL.
        APPEND |Work Order Date '{ <row>-workorderdate }' is not a valid DD/MM/YYYY date| TO lt_row_errors.
      ENDIF.

      IF <row>-workvalidfrom IS NOT INITIAL AND lv_valid_from IS INITIAL.
        APPEND |Valid From '{ <row>-workvalidfrom }' is not a valid DD/MM/YYYY date| TO lt_row_errors.
      ENDIF.

      IF <row>-workvalidto IS NOT INITIAL AND lv_valid_to IS INITIAL.
        APPEND |Valid To '{ <row>-workvalidto }' is not a valid DD/MM/YYYY date| TO lt_row_errors.
      ENDIF.

      IF lv_valid_from IS NOT INITIAL AND lv_valid_to IS NOT INITIAL AND lv_valid_from > lv_valid_to.
        APPEND 'Valid From must not be after Valid To' TO lt_row_errors.
      ENDIF.

      IF lt_row_errors IS NOT INITIAL.
        lv_error_count += 1.
        LOOP AT lt_row_errors INTO DATA(lv_err_text).
          APPEND VALUE #( %cid = keys[ 1 ]-%cid
                           %msg = new_message_with_text(
                                    severity = if_abap_behv_message=>severity-error
                                    text     = |Row { lv_excel_row }: { lv_err_text }| )
                         ) TO reported-zrworkordcbo.
        ENDLOOP.
        CONTINUE.
      ENDIF.

      lv_ok_count += 1.
      lv_cid += 1.

      APPEND VALUE #(
        %cid                = |CREATE_{ lv_cid }|
        ServiceMaterial     = <row>-servicematerial
        NonValuatedMaterial = <row>-nonvaluatedmaterial
        Plant               = <row>-plant
        WorkOrderNo         = <row>-workorderno
        WorkOrderDate       = lv_wo_date
        Workvalidfrom       = lv_valid_from
        Workvalidto         = lv_valid_to
        %control-ServiceMaterial     = if_abap_behv=>mk-on
        %control-NonValuatedMaterial = if_abap_behv=>mk-on
        %control-Plant                = if_abap_behv=>mk-on
        %control-WorkOrderNo          = if_abap_behv=>mk-on
        %control-WorkOrderDate        = if_abap_behv=>mk-on
        %control-Workvalidfrom        = if_abap_behv=>mk-on
        %control-Workvalidto          = if_abap_behv=>mk-on
      ) TO lt_create.
    ENDLOOP.

    IF lt_create IS NOT INITIAL.

      MODIFY ENTITIES OF zr_workord_cbo IN LOCAL MODE
        ENTITY zrworkordcbo
        CREATE FIELDS ( ServiceMaterial NonValuatedMaterial Plant
                         WorkOrderNo WorkOrderDate Workvalidfrom Workvalidto )
        WITH lt_create
        MAPPED   DATA(ls_create_mapped)
        FAILED   DATA(ls_create_failed)
        REPORTED DATA(ls_create_reported).

      mapped-zrworkordcbo   = CORRESPONDING #( ls_create_mapped-zrworkordcbo ).
      failed-zrworkordcbo   = CORRESPONDING #( BASE ( failed-zrworkordcbo )   ls_create_failed-zrworkordcbo ).
      reported-zrworkordcbo = CORRESPONDING #( BASE ( reported-zrworkordcbo ) ls_create_reported-zrworkordcbo ).

      lv_ok_count = lv_ok_count - lines( ls_create_failed-zrworkordcbo ).

    ENDIF.

    APPEND VALUE #( %cid = keys[ 1 ]-%cid
                     %msg = new_message_with_text(
                              severity = COND #( WHEN lv_error_count = 0 THEN if_abap_behv_message=>severity-success
                                                  ELSE if_abap_behv_message=>severity-warning )
                              text     = |Upload finished: { lv_ok_count } created, { lv_skip_count } already existing skipped, { lv_error_count } row(s) had errors.| )
                   ) TO reported-zrworkordcbo.

  ENDMETHOD.

ENDCLASS.


