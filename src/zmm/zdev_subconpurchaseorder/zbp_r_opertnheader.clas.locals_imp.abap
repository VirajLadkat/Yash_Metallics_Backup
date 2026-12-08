CLASS lhc_zropertnheader DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      get_global_authorizations FOR GLOBAL AUTHORIZATION
        IMPORTING REQUEST requested_authorizations FOR zropertnheader
        RESULT result,
      uploadexcel FOR MODIFY
            keys FOR ACTION zropertnheader~uploadexcel,

       is_valid_number
        importing  iv_value type string
        returning VALUE(rv_ok) type abap_bool.

*      augment_operations FOR MODIFY
*        IMPORTING entities_create_ba FOR CREATE ZrOpertnheader\_Operations.
ENDCLASS.

CLASS lhc_zropertnheader IMPLEMENTATION.
  METHOD get_global_authorizations.
    result-%create = if_abap_behv=>auth-allowed.
    result-%update = if_abap_behv=>auth-allowed.
    result-%delete = if_abap_behv=>auth-allowed.
  ENDMETHOD.

*  METHOD augment_operations.
*    " 1. Read the parent Header's Material
*    READ ENTITIES OF zr_opertnheader IN LOCAL MODE
*      ENTITY ZrOpertnheader
*        FIELDS ( Material )
*        WITH CORRESPONDING #( entities_create_ba )
*      RESULT DATA(lt_headers).
*
*    " 2. Augment the child create request with Material before instance creation
*    MODIFY AUGMENTING ENTITIES OF zr_opertnheader
*      ENTITY ZrOpertnheader
*        CREATE BY \_Operations
*        FROM VALUE #( FOR header IN entities_create_ba (
*          %tky    = header-%tky
*          %target = VALUE #( FOR item IN header-%target (
*            CORRESPONDING #( item )
*            Material          = VALUE #( lt_headers[ KEY id %tky = header-%tky ]-Material OPTIONAL )
*            %control-Material = if_abap_behv=>mk-on
*          ) )
*        ) ).
*  ENDMETHOD.


  METHOD is_valid_number.
    DATA lv_num TYPE decfloat34.
    rv_ok = abap_false.
    IF iv_value IS INITIAL.
      rv_ok = abap_true.          " blank = 0
      RETURN.
    ENDIF.
    TRY.
        lv_num = iv_value.
        rv_ok  = abap_true.
      CATCH cx_sy_conversion_no_number cx_sy_conversion_overflow.
        rv_ok = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD uploadexcel.

    " Columns A..H exactly as in the upload template
    TYPES:
      BEGIN OF ty_excel_row,
        material      TYPE string,
        supplier      TYPE string,
        castingvendor TYPE string,
        opsrno        TYPE string,
        opdesc        TYPE string,
        price         TYPE string,
        boringqty     TYPE string,
        uom           TYPE string,
      END OF ty_excel_row.

    TYPES: BEGIN OF ty_mat,
             material TYPE zdt_opertnheader-material,
           END OF ty_mat.

    DATA: lv_file_content TYPE xstring,
          lt_sheet_data   TYPE STANDARD TABLE OF ty_excel_row WITH EMPTY KEY,
          lt_valid        TYPE STANDARD TABLE OF ty_excel_row WITH EMPTY KEY,
          lt_mat          TYPE STANDARD TABLE OF ty_mat WITH EMPTY KEY,
          lt_hdr_create   TYPE TABLE FOR CREATE zr_opertnheader,
          lt_itm_create   TYPE TABLE FOR CREATE zr_opertnheader\_Operations,
          lv_supplier     TYPE zdt_opertnheader-supplier,
          lv_castvendor   TYPE zdt_opertnheader-castingvendor,
          lv_row_no       TYPE i,
          lv_error_count  TYPE i,
          lv_hcnt         TYPE i,
          lv_icnt         TYPE i,
          lv_hdr_ok       TYPE i,
          lv_itm_ok       TYPE i.

    " ---------- 1. File ----------
    lv_file_content = VALUE #( keys[ 1 ]-%param-_streamproperties-streamproperty OPTIONAL ).

    IF lv_file_content IS INITIAL.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                      %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zropertnheader.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = `Excel file payload is empty. Please select a valid document.` )
                    ) TO reported-zropertnheader.
      RETURN.
    ENDIF.

    DATA(lo_document)  = xco_cp_xlsx=>document->for_file_content( lv_file_content )->read_access( ).
    DATA(lo_worksheet) = lo_document->get_workbook( )->worksheet->at_position( 1 ).

    " ---------- 2. Read whole sheet from row 1 ----------
    DATA(o_sel_pattern) = xco_cp_xlsx_selection=>pattern_builder->simple_from_to(
      )->from_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'A' )
      )->to_column( xco_cp_xlsx=>coordinate->for_alphabetic_value( 'H' )
      )->from_row( xco_cp_xlsx=>coordinate->for_numeric_value( 1 )
      )->get_pattern( ).

    lo_worksheet->select( o_sel_pattern
      )->row_stream(
      )->operation->write_to( REF #( lt_sheet_data )
      )->set_value_transformation(
          xco_cp_xlsx_read_access=>value_transformation->string_value
      )->execute( ).

    " ---------- 3. Validate header (first line) ----------
    DATA(ls_header) = VALUE #( lt_sheet_data[ 1 ] OPTIONAL ).

    DATA(lv_found) = |{ ls_header-material }/{ ls_header-supplier }/{ ls_header-castingvendor }/| &&
                     |{ ls_header-opsrno }/{ ls_header-opdesc }/{ ls_header-price }/| &&
                     |{ ls_header-boringqty }/{ ls_header-uom }|.

    " compare without spaces, case-insensitive
    DATA(lv_norm) = to_upper( replace( val = lv_found sub = ` ` with = `` occ = 0 ) ).

    IF lv_norm <> `MATERIAL/SUPPLIER/CASTINGVENDOR/OPERATIONSRNO/OPERATIONDESCRIPTION/PRICE/BORINGQUANTITY/UOM`.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                      %fail-cause = if_abap_behv=>cause-unspecific ) TO failed-zropertnheader.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = |Wrong column layout. Found in row 1: { lv_found } ({ lines( lt_sheet_data ) } rows read)| )
                    ) TO reported-zropertnheader.
      RETURN.
    ENDIF.

    " remove header line -> remaining lines are data (Excel row 2 onwards)
    DELETE lt_sheet_data INDEX 1.

    IF lt_sheet_data IS INITIAL.
      APPEND VALUE #( %cid = keys[ 1 ]-%cid
                      %msg = new_message_with_text(
                               severity = if_abap_behv_message=>severity-error
                               text     = `No data rows were found in the uploaded Excel file.` )
                    ) TO reported-zropertnheader.
      RETURN.
    ENDIF.

    " ---------- 4. Row cleanup + validation ----------
    LOOP AT lt_sheet_data ASSIGNING FIELD-SYMBOL(<row>).

      lv_row_no += 1.
      DATA(lv_excel_row) = lv_row_no + 1.

      " skip completely blank rows
      IF <row>-material IS INITIAL AND <row>-supplier IS INITIAL AND <row>-castingvendor IS INITIAL
         AND <row>-opsrno IS INITIAL AND <row>-opdesc IS INITIAL AND <row>-price IS INITIAL
         AND <row>-boringqty IS INITIAL AND <row>-uom IS INITIAL.
        CONTINUE.
      ENDIF.

      CONDENSE: <row>-material, <row>-supplier, <row>-castingvendor, <row>-opsrno, <row>-uom.
      REPLACE ALL OCCURRENCES OF ',' IN <row>-price     WITH ''.
      REPLACE ALL OCCURRENCES OF ',' IN <row>-boringqty WITH ''.
      CONDENSE: <row>-price, <row>-boringqty NO-GAPS.

      " internal format with leading zeros (same as UI)
      IF <row>-supplier IS NOT INITIAL.
        lv_supplier = <row>-supplier.
        <row>-supplier = |{ lv_supplier ALPHA = IN }|.
      ENDIF.
      IF <row>-castingvendor IS NOT INITIAL.
        lv_castvendor = <row>-castingvendor.
        <row>-castingvendor = |{ lv_castvendor ALPHA = IN }|.
      ENDIF.

      DATA(lt_row_errors) = VALUE string_table( ).

      IF <row>-material IS INITIAL.
        APPEND `Material is missing` TO lt_row_errors.
      ENDIF.
      IF <row>-supplier IS INITIAL.
        APPEND `Supplier is missing` TO lt_row_errors.
      ENDIF.
      IF <row>-castingvendor IS INITIAL.
        APPEND `Casting Vendor is missing` TO lt_row_errors.
      ENDIF.
      IF <row>-opsrno IS INITIAL.
        APPEND `Operation Sr No is missing` TO lt_row_errors.
      ENDIF.
      IF <row>-opdesc IS INITIAL.
        APPEND `Operation Description is missing` TO lt_row_errors.
      ENDIF.
      IF is_valid_number( <row>-price ) = abap_false.
        APPEND |Price '{ <row>-price }' is not a valid number| TO lt_row_errors.
      ENDIF.
      IF is_valid_number( <row>-boringqty ) = abap_false.
        APPEND |Boring Quantity '{ <row>-boringqty }' is not a valid number| TO lt_row_errors.
      ENDIF.

      " duplicate operation for same header inside the file
      IF line_exists( lt_valid[ material      = <row>-material
                                supplier      = <row>-supplier
                                castingvendor = <row>-castingvendor
                                opsrno        = <row>-opsrno
                                opdesc        = <row>-opdesc ] ).
        APPEND `Duplicate operation for this Material/Supplier/Casting Vendor` TO lt_row_errors.
      ENDIF.

      IF lt_row_errors IS NOT INITIAL.
        lv_error_count += 1.
        LOOP AT lt_row_errors INTO DATA(lv_err_text).
          APPEND VALUE #( %cid = keys[ 1 ]-%cid
                          %msg = new_message_with_text(
                                   severity = if_abap_behv_message=>severity-error
                                   text     = |Row { lv_excel_row }: { lv_err_text }| )
                        ) TO reported-zropertnheader.
        ENDLOOP.
        CONTINUE.
      ENDIF.

      APPEND <row> TO lt_valid.
    ENDLOOP.

    " ---------- 5. Build header + child ----------
    IF lt_valid IS NOT INITIAL.

      " FOR ALL ENTRIES needs the same type as the DB field
      LOOP AT lt_valid INTO DATA(ls_v).
        APPEND VALUE #( material = ls_v-material ) TO lt_mat.
      ENDLOOP.
      SORT lt_mat BY material.
      DELETE ADJACENT DUPLICATES FROM lt_mat COMPARING material.

      SELECT uuid, material, supplier, castingvendor
        FROM zdt_opertnheader
        FOR ALL ENTRIES IN @lt_mat
        WHERE material = @lt_mat-material
        INTO TABLE @DATA(lt_existing).

      LOOP AT lt_valid INTO DATA(ls_row)
           GROUP BY ( material      = ls_row-material
                      supplier      = ls_row-supplier
                      castingvendor = ls_row-castingvendor ) INTO DATA(grp).

        lv_hcnt += 1.
        DATA(lv_hcid) = |H{ lv_hcnt }|.

        READ TABLE lt_existing INTO DATA(ls_exist)
             WITH KEY material      = grp-material
                      supplier      = grp-supplier
                      castingvendor = grp-castingvendor.

        IF sy-subrc = 0.
          " header exists -> add operations under it (full header key)
          APPEND VALUE #( %is_draft     = if_abap_behv=>mk-off
                          Uuid          = ls_exist-uuid
                          Material      = ls_exist-material
                          Supplier      = ls_exist-supplier
                          CastingVendor = ls_exist-castingvendor )
                 TO lt_itm_create ASSIGNING FIELD-SYMBOL(<ls_itm>).
        ELSE.
          " new header
          APPEND VALUE #( %cid          = lv_hcid
                          Material      = grp-material
                          Supplier      = grp-supplier
                          CastingVendor = grp-castingvendor ) TO lt_hdr_create.

          APPEND VALUE #( %cid_ref = lv_hcid ) TO lt_itm_create ASSIGNING <ls_itm>.
        ENDIF.

        LOOP AT GROUP grp INTO DATA(ls_op).
          lv_icnt += 1.
          APPEND VALUE #( %cid                 = |I{ lv_icnt }|
                          Material             = grp-material
                          Supplier             = grp-supplier
                          CastingVendor        = grp-castingvendor
                          Operationsrno        = ls_op-opsrno
                          Operationdescription = ls_op-opdesc
                          Price                = ls_op-price
                          BoringQuantity       = ls_op-boringqty
                          Uom                  = ls_op-uom ) TO <ls_itm>-%target.
        ENDLOOP.

      ENDLOOP.

      " ---------- 6. Create ----------
      MODIFY ENTITIES OF zr_opertnheader IN LOCAL MODE
        ENTITY ZrOpertnheader
          CREATE FIELDS ( Material Supplier CastingVendor )
            WITH lt_hdr_create
          CREATE BY \_Operations
            FIELDS ( Material Supplier CastingVendor
                     Operationsrno Operationdescription
                     Price BoringQuantity Uom )
            WITH lt_itm_create
        MAPPED   DATA(ls_mapped)
        FAILED   DATA(ls_failed)
        REPORTED DATA(ls_reported).

      mapped-zropertnheader   = CORRESPONDING #( ls_mapped-zropertnheader ).
      mapped-zropertnitem     = CORRESPONDING #( ls_mapped-zropertnitem ).
      failed-zropertnheader   = CORRESPONDING #( BASE ( failed-zropertnheader )   ls_failed-zropertnheader ).
      failed-zropertnitem     = CORRESPONDING #( BASE ( failed-zropertnitem )     ls_failed-zropertnitem ).
      reported-zropertnheader = CORRESPONDING #( BASE ( reported-zropertnheader ) ls_reported-zropertnheader ).
      reported-zropertnitem   = CORRESPONDING #( BASE ( reported-zropertnitem )   ls_reported-zropertnitem ).

      lv_hdr_ok = lines( lt_hdr_create ) - lines( ls_failed-zropertnheader ).
      lv_itm_ok = lv_icnt - lines( ls_failed-zropertnitem ).

    ENDIF.

    " ---------- 7. Summary ----------
    APPEND VALUE #( %cid = keys[ 1 ]-%cid
                    %msg = new_message_with_text(
                             severity = COND #( WHEN lv_error_count = 0 AND ls_failed IS INITIAL
                                                THEN if_abap_behv_message=>severity-success
                                                ELSE if_abap_behv_message=>severity-warning )
                             text     = |Upload finished: { lv_hdr_ok } new header(s), { lv_itm_ok } operation(s) created, { lv_error_count } row(s) had errors.| )
                  ) TO reported-zropertnheader.

  ENDMETHOD.
ENDCLASS.

