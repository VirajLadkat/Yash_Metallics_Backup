CLASS zcl_quan_tran_query DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.

  PRIVATE SECTION.
    CLASS-METHODS set_qty_criticality
      CHANGING
        cs_row TYPE zce_quan_tran_hdr.
ENDCLASS.



CLASS ZCL_QUAN_TRAN_QUERY IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

    TYPES: BEGIN OF ty_stack,
             plant      TYPE werks_d,
             bom        TYPE c LENGTH 8,
             variant    TYPE c LENGTH 2,
             level      TYPE i,
             parent_qty TYPE p LENGTH 7 DECIMALS 3,
             parent_mat TYPE matnr,
             ancestor   TYPE string,
           END OF ty_stack.

    CONSTANTS lc_pipe TYPE c LENGTH 1 VALUE '|'.

    DATA lt_hdr      TYPE STANDARD TABLE OF zce_quan_tran_hdr.
    DATA lt_hdr_page TYPE STANDARD TABLE OF zce_quan_tran_hdr.
    DATA ls_hdr      TYPE zce_quan_tran_hdr.
    DATA ls_tot      TYPE zce_quan_tran_hdr.
    DATA lt_stack    TYPE STANDARD TABLE OF ty_stack.
    DATA ls_stack    TYPE ty_stack.
    DATA ls_child    TYPE ty_stack.
    DATA lt_jobs     TYPE STANDARD TABLE OF ty_stack.
    DATA lt_seen     TYPE STANDARD TABLE OF matnr WITH EMPTY KEY.

    DATA lv_waers      TYPE waers.
    DATA lv_qty        TYPE p LENGTH 7 DECIMALS 3.
    DATA lv_from       TYPE budat.
    DATA lv_to         TYPE budat.
    DATA lv_keydate    TYPE sy-datum.
    DATA lv_from_str   TYPE string.
    DATA lv_to_str     TYPE string.
    DATA lv_mat        TYPE matnr.
    DATA lv_token      TYPE string.
    DATA lv_grp_from   TYPE i.
    DATA lv_filter_var  TYPE abap_bool.
    DATA lv_filter_type TYPE abap_bool.
    DATA lv_node        TYPE n LENGTH 6.
    DATA lv_seq         TYPE i.
    DATA lv_level       TYPE c LENGTH 2.
    DATA lv_mattype     TYPE c LENGTH 4.
    DATA lv_unit_price  TYPE p LENGTH 9 DECIMALS 4.

    DATA(lv_top)  = io_request->get_paging( )->get_page_size( ).
    DATA(lv_skip) = io_request->get_paging( )->get_offset( ).
    IF lv_top < 0.
      lv_top = 9999.
    ENDIF.

    TRY.
        DATA(lt_filter) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR lt_filter.
    ENDTRY.

    DATA(lr_date)     = VALUE #( lt_filter[ name = 'POSTINGDATE' ]-range OPTIONAL ).
    DATA(lr_material) = VALUE #( lt_filter[ name = 'MATERIAL' ]-range OPTIONAL ).
    DATA(lr_mattype)  = VALUE #( lt_filter[ name = 'MATERIALTYPE' ]-range OPTIONAL ).
    DATA(lr_variant)  = VALUE #( lt_filter[ name = 'BILLOFMATERIALVARIANT' ]-range OPTIONAL ).
    DATA(lr_plant)    = VALUE #( lt_filter[ name = 'PLANT' ]-range OPTIONAL ).

    lv_from_str = VALUE #( lr_date[ 1 ]-low OPTIONAL ).
    lv_to_str   = VALUE #( lr_date[ 1 ]-high OPTIONAL ).
    REPLACE ALL OCCURRENCES OF '-' IN lv_from_str WITH ''.
    REPLACE ALL OCCURRENCES OF '-' IN lv_to_str WITH ''.
    IF strlen( lv_from_str ) >= 8.
      lv_from = lv_from_str(8).
    ENDIF.
    IF strlen( lv_to_str ) >= 8.
      lv_to = lv_to_str(8).
    ENDIF.
    IF lv_to IS INITIAL.
      lv_to = lv_from.
    ENDIF.

    lv_keydate = lv_to.
    IF lv_keydate IS INITIAL OR lv_keydate = lv_from.
      lv_keydate = sy-datum.
    ENDIF.

    LOOP AT lr_material ASSIGNING FIELD-SYMBOL(<mat>).
      IF <mat>-low CO '0123456789 '.
        <mat>-low = |{ <mat>-low ALPHA = IN }|.
      ENDIF.
    ENDLOOP.
    LOOP AT lr_variant ASSIGNING FIELD-SYMBOL(<var>).
      <var>-low = |{ <var>-low ALPHA = IN }|.
    ENDLOOP.

    lv_filter_var  = xsdbool( lr_variant IS NOT INITIAL ).
    lv_filter_type = xsdbool( lr_mattype IS NOT INITIAL ).
    lv_waers = 'INR'.

    IF lr_plant IS NOT INITIAL AND lr_material IS NOT INITIAL.

      SELECT a~plant,
             a~material,
             a~billofmaterial,
             a~billofmaterialvariant,
             p~producttype,
             d~productdescription
        FROM i_materialbomlink AS a
        INNER JOIN i_product AS p
          ON p~product = a~material
        LEFT OUTER JOIN i_productdescription_2 AS d
          ON  d~product  = a~material
          AND d~language = @sy-langu
       WHERE a~plant                      IN @lr_plant
         AND a~material                   IN @lr_material
         AND ( @lv_filter_var = @abap_false
            OR a~billofmaterialvariant    IN @lr_variant )
         AND ( @lv_filter_type = @abap_false
            OR p~producttype              IN @lr_mattype )
         AND a~billofmaterialvariantusage = '1'
         AND a~billofmaterialcategory     = 'M'
        INTO TABLE @DATA(lt_header).

      SORT lt_header BY plant material billofmaterial billofmaterialvariant.
      DELETE ADJACENT DUPLICATES FROM lt_header
        COMPARING plant material billofmaterial billofmaterialvariant.

      DATA(lr_all_mat) = lr_material.
      DATA(lr_known)   = lr_material.
      DATA(lr_wave)    = lr_material.
      DATA lt_all_link LIKE lt_header.

      SELECT a~plant,
             a~material,
             a~billofmaterial,
             a~billofmaterialvariant,
             b~billofmaterialcomponent,
             b~billofmaterialitemquantity,
             d~productdescription
        FROM i_materialbomlink AS a
        INNER JOIN i_bomcomponentwithkeydate( p_keydate = @lv_keydate ) AS b
          ON  b~billofmaterial         = a~billofmaterial
          AND b~billofmaterialvariant  = a~billofmaterialvariant
          AND b~billofmaterialcategory = a~billofmaterialcategory
        LEFT OUTER JOIN i_productdescription_2 AS d
          ON  d~product  = b~billofmaterialcomponent
          AND d~language = @sy-langu
       WHERE a~plant                      IN @lr_plant
         AND a~material                   IN @lr_wave
         AND a~billofmaterialvariantusage = '1'
         AND a~billofmaterialcategory     = 'M'
         AND b~isdeleted                  IS INITIAL
         AND b~billofmaterialcomponent    IS NOT INITIAL
        INTO TABLE @DATA(lt_all_comp).

      SELECT a~plant,
             a~material,
             a~billofmaterial,
             a~billofmaterialvariant,
             d~productdescription
        FROM i_materialbomlink AS a
        LEFT OUTER JOIN i_productdescription_2 AS d
          ON  d~product  = a~material
          AND d~language = @sy-langu
       WHERE a~plant                      IN @lr_plant
         AND a~material                   IN @lr_wave
         AND a~billofmaterialvariantusage = '1'
         AND a~billofmaterialcategory     = 'M'
        INTO TABLE @lt_all_link.

      DO 9 TIMES.
        CLEAR lr_wave.
        LOOP AT lt_all_comp INTO DATA(ls_wcomp).
          DATA(lv_comp_str) = CONV string( ls_wcomp-billofmaterialcomponent ).
          APPEND VALUE #( sign = 'I' option = 'EQ' low = lv_comp_str ) TO lr_all_mat.
          READ TABLE lr_known WITH KEY low = lv_comp_str TRANSPORTING NO FIELDS.
          IF sy-subrc <> 0.
            APPEND VALUE #( sign = 'I' option = 'EQ' low = lv_comp_str ) TO lr_known.
            APPEND VALUE #( sign = 'I' option = 'EQ' low = lv_comp_str ) TO lr_wave.
          ENDIF.
        ENDLOOP.
        SORT lr_wave BY low.
        DELETE ADJACENT DUPLICATES FROM lr_wave COMPARING low.
        IF lr_wave IS INITIAL.
          EXIT.
        ENDIF.

        SELECT a~plant,
               a~material,
               a~billofmaterial,
               a~billofmaterialvariant,
               d~productdescription
          FROM i_materialbomlink AS a
          LEFT OUTER JOIN i_productdescription_2 AS d
            ON  d~product  = a~material
            AND d~language = @sy-langu
         WHERE a~plant                      IN @lr_plant
           AND a~material                   IN @lr_wave
           AND a~billofmaterialvariantusage = '1'
           AND a~billofmaterialcategory     = 'M'
          APPENDING TABLE @lt_all_link.

        SELECT a~plant,
               a~material,
               a~billofmaterial,
               a~billofmaterialvariant,
               b~billofmaterialcomponent,
               b~billofmaterialitemquantity,
               d~productdescription
          FROM i_materialbomlink AS a
          INNER JOIN i_bomcomponentwithkeydate( p_keydate = @lv_keydate ) AS b
            ON  b~billofmaterial         = a~billofmaterial
            AND b~billofmaterialvariant  = a~billofmaterialvariant
            AND b~billofmaterialcategory = a~billofmaterialcategory
          LEFT OUTER JOIN i_productdescription_2 AS d
            ON  d~product  = b~billofmaterialcomponent
            AND d~language = @sy-langu
         WHERE a~plant                      IN @lr_plant
           AND a~material                   IN @lr_wave
           AND a~billofmaterialvariantusage = '1'
           AND a~billofmaterialcategory     = 'M'
           AND b~isdeleted                  IS INITIAL
           AND b~billofmaterialcomponent    IS NOT INITIAL
          APPENDING TABLE @lt_all_comp.
      ENDDO.

      SORT lt_all_link BY plant material billofmaterialvariant.
      DELETE ADJACENT DUPLICATES FROM lt_all_link
        COMPARING plant material.

      SORT lt_all_comp BY plant material billofmaterial billofmaterialvariant billofmaterialcomponent.
      DELETE ADJACENT DUPLICATES FROM lt_all_comp
        COMPARING plant material billofmaterial billofmaterialvariant billofmaterialcomponent.

      SORT lr_all_mat BY low.
      DELETE ADJACENT DUPLICATES FROM lr_all_mat COMPARING low.

      SELECT product,
             productmanufacturernumber,
             productstandardid,
             industrystandardname
        FROM i_product
       WHERE product IN @lr_all_mat
        INTO TABLE @DATA(lt_prod_details).
      SORT lt_prod_details BY product.

      SELECT material,
             plant,
             inventoryspecialstocktype,
             SUM( matlwrhsstkqtyinmatlbaseunit ) AS qty
        FROM i_materialstock_2
       WHERE material               IN @lr_all_mat
         AND plant                  IN @lr_plant
         AND matldoclatestpostgdate <= @lv_from
       GROUP BY material, plant, inventoryspecialstocktype
        INTO TABLE @DATA(lt_op).

      SELECT material,
             plant,
             inventoryspecialstocktype,
             SUM( matlwrhsstkqtyinmatlbaseunit ) AS qty
        FROM i_materialstock_2
       WHERE material IN @lr_all_mat
         AND plant    IN @lr_plant
       GROUP BY material, plant, inventoryspecialstocktype
        INTO TABLE @DATA(lt_cl_stock).
      SORT lt_cl_stock BY material plant inventoryspecialstocktype.

      SELECT product AS material,
             plant,
             inventoryspecialstocktype,
             SUM( stockvalueincccrcy ) AS val
        FROM i_stockquantitycurrentvalue_2( p_displaycurrency = @lv_waers )
       WHERE product           IN @lr_all_mat
         AND plant             IN @lr_plant
         AND valuationareatype = '1'
       GROUP BY product, plant, inventoryspecialstocktype
        INTO TABLE @DATA(lt_cl_val).
      SORT lt_cl_val BY material plant inventoryspecialstocktype.

      SELECT item~material,
             item~plant,
             item~goodsmovementtype,
             item~debitcreditcode,
             del~deliverydocumenttype,
             SUM( item~quantityinbaseunit )       AS qty,
             SUM( item~totalgoodsmvtamtincccrcy ) AS val
        FROM i_materialdocumentitem_2 AS item
        LEFT OUTER JOIN i_deliverydocument AS del
          ON del~deliverydocument = item~deliverydocument
       WHERE item~material IN @lr_all_mat
         AND item~plant    IN @lr_plant
         AND item~postingdate BETWEEN @lv_from AND @lv_to
         AND ( item~goodsmovementtype IN ( '911', '912', '941', '942', '943',
                                           '944', '945', '946', '952', '541', '542' )
            OR ( item~goodsmovementiscancelled IS INITIAL
             AND item~reversedmaterialdocument IS INITIAL ) )
       GROUP BY item~material,
                item~plant,
                item~goodsmovementtype,
                item~debitcreditcode,
                del~deliverydocumenttype
        INTO TABLE @DATA(lt_mov).

      LOOP AT lt_header INTO DATA(ls_header).

        lv_grp_from = lines( lt_hdr ) + 1.
        lv_node     = 0.
        CLEAR lt_stack.
        CLEAR lt_seen.

        CLEAR ls_hdr.
        lv_node                          = lv_node + 1.
        ls_hdr-postingdate               = lv_from.
        ls_hdr-explosionnode             = lv_node.
        ls_hdr-plant                     = ls_header-plant.
        ls_hdr-material                  = ls_header-material.
        ls_hdr-materialtype              = ls_header-producttype.
        ls_hdr-parentmaterial            = ls_header-material.
        ls_hdr-billofmaterial            = ls_header-billofmaterial.
        ls_hdr-billofmaterialvariant     = ls_header-billofmaterialvariant.
        ls_hdr-billofmaterialcomponent   = ls_header-material.
        ls_hdr-bomlevel                  = '0'.
        ls_hdr-bomitemqty                = 1.
        ls_hdr-productdescription        = ls_header-productdescription.
        READ TABLE lt_prod_details ASSIGNING FIELD-SYMBOL(<fs_hpdet>)
             WITH KEY product = ls_header-material
             BINARY SEARCH.
        IF sy-subrc = 0.
          ls_hdr-drawingnumber = <fs_hpdet>-industrystandardname.
          IF <fs_hpdet>-productmanufacturernumber IS NOT INITIAL.
            ls_hdr-partnumber = <fs_hpdet>-productmanufacturernumber.
          ELSE.
            ls_hdr-partnumber = <fs_hpdet>-productstandardid.
          ENDIF.
        ENDIF.
        " Criticality: 0=none 1=red 2=orange 3=green 5=blue
        ls_hdr-rowhighlight              = 5.
        set_qty_criticality( CHANGING cs_row = ls_hdr ).
        lv_mat                           = ls_header-material.
        lv_mattype                       = ls_header-producttype.
        ls_hdr-currencycode              = lv_waers.

        LOOP AT lt_op INTO DATA(ls_op)
             WHERE material = lv_mat AND plant = ls_header-plant.
          IF ls_op-inventoryspecialstocktype = 'O'.
            ls_hdr-vendoropeningstock = ls_hdr-vendoropeningstock + ls_op-qty.
          ELSE.
            ls_hdr-inhouseopeningstock = ls_hdr-inhouseopeningstock + ls_op-qty.
          ENDIF.
        ENDLOOP.
        ls_hdr-openingstock      = ls_hdr-inhouseopeningstock + ls_hdr-vendoropeningstock.
        ls_hdr-openingstocktotal = ls_hdr-openingstock.

        LOOP AT lt_cl_stock INTO DATA(ls_cl_stk)
             WHERE material = lv_mat AND plant = ls_header-plant.
          IF ls_cl_stk-inventoryspecialstocktype = 'O'.
            ls_hdr-vendorclosingstock = ls_hdr-vendorclosingstock + ls_cl_stk-qty.
          ELSE.
            ls_hdr-inhouseclosingstock = ls_hdr-inhouseclosingstock + ls_cl_stk-qty.
          ENDIF.
        ENDLOOP.
        ls_hdr-closingstock = ls_hdr-inhouseclosingstock + ls_hdr-vendorclosingstock.

        READ TABLE lt_cl_val INTO DATA(ls_cl_val)
             WITH KEY material                  = lv_mat
                      plant                     = ls_header-plant
                      inventoryspecialstocktype = ' '
             BINARY SEARCH.
        IF sy-subrc = 0.
          ls_hdr-inhouseclosingstockvalue = ls_cl_val-val.
        ENDIF.

        CLEAR lv_unit_price.
        IF ls_hdr-inhouseclosingstock > 0 AND ls_hdr-inhouseclosingstockvalue > 0.
          lv_unit_price = ls_hdr-inhouseclosingstockvalue / ls_hdr-inhouseclosingstock.
        ELSEIF ls_hdr-closingstock > 0 AND ls_hdr-inhouseclosingstockvalue > 0.
          lv_unit_price = ls_hdr-inhouseclosingstockvalue / ls_hdr-closingstock.
        ENDIF.

        READ TABLE lt_cl_val INTO DATA(ls_cl_val_o)
             WITH KEY material                  = lv_mat
                      plant                     = ls_header-plant
                      inventoryspecialstocktype = 'O'
             BINARY SEARCH.
        IF sy-subrc = 0 AND ls_cl_val_o-val > 0.
          ls_hdr-vendorclosingstockvalue = ls_cl_val_o-val.
        ELSEIF ls_hdr-vendorclosingstock IS NOT INITIAL AND lv_unit_price > 0.
          ls_hdr-vendorclosingstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
        ENDIF.

        IF ls_hdr-vendoropeningstock IS NOT INITIAL AND lv_unit_price > 0.
          ls_hdr-vendorprovstockvalue = ls_hdr-vendoropeningstock * lv_unit_price.
        ELSEIF ls_hdr-vendorclosingstock IS NOT INITIAL AND lv_unit_price > 0.
          ls_hdr-vendorprovstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
        ENDIF.

        IF ls_hdr-inhouseopeningstock IS NOT INITIAL AND lv_unit_price > 0.
          ls_hdr-inhouseopeningstockvalue = ls_hdr-inhouseopeningstock * lv_unit_price.
        ENDIF.

        ls_hdr-openingstockvalue = ls_hdr-inhouseopeningstockvalue + ls_hdr-vendorprovstockvalue.

        LOOP AT lt_mov INTO DATA(ls_mov)
             WHERE material = lv_mat AND plant = ls_header-plant.
          lv_qty = ls_mov-qty.
          CASE ls_mov-goodsmovementtype.
            WHEN '951'. ls_hdr-qty951 = ls_hdr-qty951 + lv_qty.
            WHEN '101'.
              ls_hdr-qty101 = ls_hdr-qty101 + lv_qty.
              ls_hdr-purchasevalue = ls_hdr-purchasevalue + ls_mov-val.
            WHEN '542'.
              IF ls_mov-debitcreditcode = 'S'.
                ls_hdr-qty542 = ls_hdr-qty542 + lv_qty.
              ENDIF.
            WHEN '657'. ls_hdr-qty657 = ls_hdr-qty657 + lv_qty.
            WHEN '942'.
              IF ls_mov-debitcreditcode = 'S'.
                ls_hdr-qty942 = ls_hdr-qty942 + lv_qty.
              ENDIF.
            WHEN '945'.
              IF ls_mov-debitcreditcode = 'S'.
                ls_hdr-qty945 = ls_hdr-qty945 + lv_qty.
              ENDIF.
            WHEN '944'.
              IF ls_mov-debitcreditcode = 'S'.
                ls_hdr-qty944 = ls_hdr-qty944 + lv_qty.
              ENDIF.
            WHEN '912'.
              IF ls_mov-debitcreditcode = 'S'.
                ls_hdr-qty912 = ls_hdr-qty912 + lv_qty.
              ENDIF.
            WHEN '541'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qty541 = ls_hdr-qty541 + lv_qty.
              ENDIF.
            WHEN '941'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qty941 = ls_hdr-qty941 + lv_qty.
              ENDIF.
            WHEN '943'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qty943 = ls_hdr-qty943 + lv_qty.
              ENDIF.
            WHEN '946'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qty946 = ls_hdr-qty946 + lv_qty.
              ENDIF.
            WHEN '911'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qty911 = ls_hdr-qty911 + lv_qty.
              ENDIF.
            WHEN '952'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qty952 = ls_hdr-qty952 + lv_qty.
              ENDIF.
            WHEN '161' OR '122'.
              ls_hdr-qty161_122 = ls_hdr-qty161_122 + lv_qty.
              ls_hdr-purchasereturnvalue = ls_hdr-purchasereturnvalue + ls_mov-val.
            WHEN '551' OR '555' OR '553'.
              IF ls_mov-debitcreditcode = 'H'.
                ls_hdr-qtyscrap = ls_hdr-qtyscrap + lv_qty.
              ENDIF.
            WHEN '601'.
              IF ls_mov-deliverydocumenttype = 'LO'.
                ls_hdr-qty601lo = ls_hdr-qty601lo + lv_qty.
              ELSE.
                ls_hdr-qty601lf = ls_hdr-qty601lf + lv_qty.
              ENDIF.
          ENDCASE.
        ENDLOOP.

        IF lv_unit_price IS INITIAL AND ls_hdr-qty101 > 0 AND ls_hdr-purchasevalue > 0.
          lv_unit_price = ls_hdr-purchasevalue / ls_hdr-qty101.
          IF ls_hdr-inhouseclosingstockvalue IS INITIAL AND ls_hdr-inhouseclosingstock > 0.
            ls_hdr-inhouseclosingstockvalue = ls_hdr-inhouseclosingstock * lv_unit_price.
          ENDIF.
          IF ls_hdr-vendorclosingstockvalue IS INITIAL AND ls_hdr-vendorclosingstock > 0.
            ls_hdr-vendorclosingstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
          ENDIF.
          IF ls_hdr-inhouseopeningstockvalue IS INITIAL AND ls_hdr-inhouseopeningstock > 0.
            ls_hdr-inhouseopeningstockvalue = ls_hdr-inhouseopeningstock * lv_unit_price.
          ENDIF.
          IF ls_hdr-vendorprovstockvalue IS INITIAL.
            IF ls_hdr-vendoropeningstock > 0.
              ls_hdr-vendorprovstockvalue = ls_hdr-vendoropeningstock * lv_unit_price.
            ELSEIF ls_hdr-vendorclosingstock > 0.
              ls_hdr-vendorprovstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
            ENDIF.
          ENDIF.
          ls_hdr-openingstockvalue = ls_hdr-inhouseopeningstockvalue + ls_hdr-vendorprovstockvalue.
        ENDIF.

        ls_hdr-closingstockvalue = ls_hdr-inhouseclosingstockvalue + ls_hdr-vendorclosingstockvalue.
        IF ls_hdr-closingstockvalue IS INITIAL.
          ls_hdr-closingstockvalue = ls_hdr-openingstockvalue + ls_hdr-purchasevalue - ls_hdr-purchasereturnvalue.
        ENDIF.

        ls_hdr-expectedclosingstock =
            ls_hdr-openingstocktotal
          + ls_hdr-qty951 + ls_hdr-qty101 + ls_hdr-qty542 + ls_hdr-qty657
          + ls_hdr-qty942 + ls_hdr-qty945 + ls_hdr-qty944 + ls_hdr-qty912
          - ls_hdr-qty601lo - ls_hdr-qty161_122 - ls_hdr-qty541 - ls_hdr-qty601lf
          - ls_hdr-qty941 - ls_hdr-qty943 - ls_hdr-qty946
          - ls_hdr-qty911 - ls_hdr-qty952 - ls_hdr-qtyscrap.
        ls_hdr-differenceqty = ls_hdr-closingstock - ls_hdr-expectedclosingstock.
        APPEND ls_hdr TO lt_hdr.
        APPEND lv_mat TO lt_seen.

        CLEAR ls_stack.
        ls_stack-plant      = ls_header-plant.
        ls_stack-bom        = ls_header-billofmaterial.
        ls_stack-variant    = ls_header-billofmaterialvariant.
        ls_stack-level      = 0.
        ls_stack-parent_qty = 1.
        ls_stack-parent_mat = ls_header-material.
        ls_stack-ancestor   = lc_pipe && CONV string( ls_header-material ) && lc_pipe.
        APPEND ls_stack TO lt_stack.

        WHILE lt_stack IS NOT INITIAL.
          ls_stack = lt_stack[ 1 ].
          DELETE lt_stack INDEX 1.
          IF ls_stack-level >= 10.
            CONTINUE.
          ENDIF.

          CLEAR lt_jobs.

          LOOP AT lt_all_comp INTO DATA(ls_comp)
               WHERE plant                 = ls_stack-plant
                 AND billofmaterial        = ls_stack-bom
                 AND billofmaterialvariant = ls_stack-variant.

            CLEAR ls_hdr.
            lv_node                        = lv_node + 1.
            lv_level                       = |{ ls_stack-level + 1 }|.
            CONDENSE lv_level.
            ls_hdr-postingdate             = lv_from.
            ls_hdr-explosionnode           = lv_node.
            ls_hdr-plant                   = ls_header-plant.
            ls_hdr-material                = ls_header-material.
            ls_hdr-materialtype            = lv_mattype.
            ls_hdr-parentmaterial          = ls_stack-parent_mat.
            ls_hdr-billofmaterial          = ls_header-billofmaterial.
            ls_hdr-billofmaterialvariant   = ls_header-billofmaterialvariant.
            lv_mat                         = ls_comp-billofmaterialcomponent.
            ls_hdr-billofmaterialcomponent = lv_mat.
            ls_hdr-bomlevel                = lv_level.
            ls_hdr-bomitemqty              = ls_stack-parent_qty * ls_comp-billofmaterialitemquantity.
            ls_hdr-productdescription      = ls_comp-productdescription.
            READ TABLE lt_prod_details ASSIGNING FIELD-SYMBOL(<fs_cpdet>)
                 WITH KEY product = lv_mat
                 BINARY SEARCH.
            IF sy-subrc = 0.
              ls_hdr-drawingnumber = <fs_cpdet>-industrystandardname.
              IF <fs_cpdet>-productmanufacturernumber IS NOT INITIAL.
                ls_hdr-partnumber = <fs_cpdet>-productmanufacturernumber.
              ELSE.
                ls_hdr-partnumber = <fs_cpdet>-productstandardid.
              ENDIF.
            ENDIF.
            CASE lv_level.
              WHEN '1'. ls_hdr-rowhighlight = 3.
              WHEN '2'. ls_hdr-rowhighlight = 1.
              WHEN '3'. ls_hdr-rowhighlight = 2.
              WHEN OTHERS. ls_hdr-rowhighlight = 0.
            ENDCASE.
            ls_hdr-currencycode            = lv_waers.
            set_qty_criticality( CHANGING cs_row = ls_hdr ).

            LOOP AT lt_op INTO ls_op
                 WHERE material = lv_mat AND plant = ls_header-plant.
              IF ls_op-inventoryspecialstocktype = 'O'.
                ls_hdr-vendoropeningstock = ls_hdr-vendoropeningstock + ls_op-qty.
              ELSE.
                ls_hdr-inhouseopeningstock = ls_hdr-inhouseopeningstock + ls_op-qty.
              ENDIF.
            ENDLOOP.
            ls_hdr-openingstock      = ls_hdr-inhouseopeningstock + ls_hdr-vendoropeningstock.
            ls_hdr-openingstocktotal = ls_hdr-openingstock.

            LOOP AT lt_cl_stock INTO ls_cl_stk
                 WHERE material = lv_mat AND plant = ls_header-plant.
              IF ls_cl_stk-inventoryspecialstocktype = 'O'.
                ls_hdr-vendorclosingstock = ls_hdr-vendorclosingstock + ls_cl_stk-qty.
              ELSE.
                ls_hdr-inhouseclosingstock = ls_hdr-inhouseclosingstock + ls_cl_stk-qty.
              ENDIF.
            ENDLOOP.
            ls_hdr-closingstock = ls_hdr-inhouseclosingstock + ls_hdr-vendorclosingstock.

            READ TABLE lt_cl_val INTO ls_cl_val
                 WITH KEY material                  = lv_mat
                          plant                     = ls_header-plant
                          inventoryspecialstocktype = ' '
                 BINARY SEARCH.
            IF sy-subrc = 0.
              ls_hdr-inhouseclosingstockvalue = ls_cl_val-val.
            ENDIF.

            CLEAR lv_unit_price.
            IF ls_hdr-inhouseclosingstock > 0 AND ls_hdr-inhouseclosingstockvalue > 0.
              lv_unit_price = ls_hdr-inhouseclosingstockvalue / ls_hdr-inhouseclosingstock.
            ELSEIF ls_hdr-closingstock > 0 AND ls_hdr-inhouseclosingstockvalue > 0.
              lv_unit_price = ls_hdr-inhouseclosingstockvalue / ls_hdr-closingstock.
            ENDIF.

            READ TABLE lt_cl_val INTO ls_cl_val_o
                 WITH KEY material                  = lv_mat
                          plant                     = ls_header-plant
                          inventoryspecialstocktype = 'O'
                 BINARY SEARCH.
            IF sy-subrc = 0 AND ls_cl_val_o-val > 0.
              ls_hdr-vendorclosingstockvalue = ls_cl_val_o-val.
            ELSEIF ls_hdr-vendorclosingstock IS NOT INITIAL AND lv_unit_price > 0.
              ls_hdr-vendorclosingstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
            ENDIF.

            IF ls_hdr-vendoropeningstock IS NOT INITIAL AND lv_unit_price > 0.
              ls_hdr-vendorprovstockvalue = ls_hdr-vendoropeningstock * lv_unit_price.
            ELSEIF ls_hdr-vendorclosingstock IS NOT INITIAL AND lv_unit_price > 0.
              ls_hdr-vendorprovstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
            ENDIF.

            IF ls_hdr-inhouseopeningstock IS NOT INITIAL AND lv_unit_price > 0.
              ls_hdr-inhouseopeningstockvalue = ls_hdr-inhouseopeningstock * lv_unit_price.
            ENDIF.

            ls_hdr-openingstockvalue = ls_hdr-inhouseopeningstockvalue + ls_hdr-vendorprovstockvalue.

            LOOP AT lt_mov INTO ls_mov
                 WHERE material = lv_mat AND plant = ls_header-plant.
              lv_qty = ls_mov-qty.
              CASE ls_mov-goodsmovementtype.
                WHEN '951'. ls_hdr-qty951 = ls_hdr-qty951 + lv_qty.
                WHEN '101'.
                  ls_hdr-qty101 = ls_hdr-qty101 + lv_qty.
                  ls_hdr-purchasevalue = ls_hdr-purchasevalue + ls_mov-val.
                WHEN '542'.
                  IF ls_mov-debitcreditcode = 'S'.
                    ls_hdr-qty542 = ls_hdr-qty542 + lv_qty.
                  ENDIF.
                WHEN '657'. ls_hdr-qty657 = ls_hdr-qty657 + lv_qty.
                WHEN '942'.
                  IF ls_mov-debitcreditcode = 'S'.
                    ls_hdr-qty942 = ls_hdr-qty942 + lv_qty.
                  ENDIF.
                WHEN '945'.
                  IF ls_mov-debitcreditcode = 'S'.
                    ls_hdr-qty945 = ls_hdr-qty945 + lv_qty.
                  ENDIF.
                WHEN '944'.
                  IF ls_mov-debitcreditcode = 'S'.
                    ls_hdr-qty944 = ls_hdr-qty944 + lv_qty.
                  ENDIF.
                WHEN '912'.
                  IF ls_mov-debitcreditcode = 'S'.
                    ls_hdr-qty912 = ls_hdr-qty912 + lv_qty.
                  ENDIF.
                WHEN '541'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qty541 = ls_hdr-qty541 + lv_qty.
                  ENDIF.
                WHEN '941'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qty941 = ls_hdr-qty941 + lv_qty.
                  ENDIF.
                WHEN '943'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qty943 = ls_hdr-qty943 + lv_qty.
                  ENDIF.
                WHEN '946'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qty946 = ls_hdr-qty946 + lv_qty.
                  ENDIF.
                WHEN '911'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qty911 = ls_hdr-qty911 + lv_qty.
                  ENDIF.
                WHEN '952'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qty952 = ls_hdr-qty952 + lv_qty.
                  ENDIF.
                WHEN '161' OR '122'.
                  ls_hdr-qty161_122 = ls_hdr-qty161_122 + lv_qty.
                  ls_hdr-purchasereturnvalue = ls_hdr-purchasereturnvalue + ls_mov-val.
                WHEN '551' OR '555' OR '553'.
                  IF ls_mov-debitcreditcode = 'H'.
                    ls_hdr-qtyscrap = ls_hdr-qtyscrap + lv_qty.
                  ENDIF.
                WHEN '601'.
                  IF ls_mov-deliverydocumenttype = 'LO'.
                    ls_hdr-qty601lo = ls_hdr-qty601lo + lv_qty.
                  ELSE.
                    ls_hdr-qty601lf = ls_hdr-qty601lf + lv_qty.
                  ENDIF.
              ENDCASE.
            ENDLOOP.

            IF lv_unit_price IS INITIAL AND ls_hdr-qty101 > 0 AND ls_hdr-purchasevalue > 0.
              lv_unit_price = ls_hdr-purchasevalue / ls_hdr-qty101.
              IF ls_hdr-inhouseclosingstockvalue IS INITIAL AND ls_hdr-inhouseclosingstock > 0.
                ls_hdr-inhouseclosingstockvalue = ls_hdr-inhouseclosingstock * lv_unit_price.
              ENDIF.
              IF ls_hdr-vendorclosingstockvalue IS INITIAL AND ls_hdr-vendorclosingstock > 0.
                ls_hdr-vendorclosingstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
              ENDIF.
              IF ls_hdr-inhouseopeningstockvalue IS INITIAL AND ls_hdr-inhouseopeningstock > 0.
                ls_hdr-inhouseopeningstockvalue = ls_hdr-inhouseopeningstock * lv_unit_price.
              ENDIF.
              IF ls_hdr-vendorprovstockvalue IS INITIAL.
                IF ls_hdr-vendoropeningstock > 0.
                  ls_hdr-vendorprovstockvalue = ls_hdr-vendoropeningstock * lv_unit_price.
                ELSEIF ls_hdr-vendorclosingstock > 0.
                  ls_hdr-vendorprovstockvalue = ls_hdr-vendorclosingstock * lv_unit_price.
                ENDIF.
              ENDIF.
              ls_hdr-openingstockvalue = ls_hdr-inhouseopeningstockvalue + ls_hdr-vendorprovstockvalue.
            ENDIF.

            ls_hdr-closingstockvalue = ls_hdr-inhouseclosingstockvalue + ls_hdr-vendorclosingstockvalue.
            IF ls_hdr-closingstockvalue IS INITIAL.
              ls_hdr-closingstockvalue = ls_hdr-openingstockvalue + ls_hdr-purchasevalue - ls_hdr-purchasereturnvalue.
            ENDIF.

            ls_hdr-expectedclosingstock =
                ls_hdr-openingstocktotal
              + ls_hdr-qty951 + ls_hdr-qty101 + ls_hdr-qty542 + ls_hdr-qty657
              + ls_hdr-qty942 + ls_hdr-qty945 + ls_hdr-qty944 + ls_hdr-qty912
              - ls_hdr-qty601lo - ls_hdr-qty161_122 - ls_hdr-qty541 - ls_hdr-qty601lf
              - ls_hdr-qty941 - ls_hdr-qty943 - ls_hdr-qty946
              - ls_hdr-qty911 - ls_hdr-qty952 - ls_hdr-qtyscrap.
            ls_hdr-differenceqty = ls_hdr-closingstock - ls_hdr-expectedclosingstock.
            APPEND ls_hdr TO lt_hdr.

            lv_token = lc_pipe && CONV string( lv_mat ) && lc_pipe.
            READ TABLE lt_all_link INTO DATA(ls_sub)
                 WITH KEY plant    = ls_header-plant
                          material = lv_mat.
            IF sy-subrc = 0
               AND ls_stack-ancestor NS lv_token.
              CLEAR ls_child.
              ls_child-plant      = ls_header-plant.
              ls_child-bom        = ls_sub-billofmaterial.
              ls_child-variant    = ls_sub-billofmaterialvariant.
              ls_child-level      = ls_stack-level + 1.
              ls_child-parent_qty = ls_hdr-bomitemqty.
              ls_child-parent_mat = lv_mat.
              ls_child-ancestor   = ls_stack-ancestor && lv_token.
              APPEND ls_child TO lt_jobs.
            ENDIF.
          ENDLOOP.

          lv_seq = lines( lt_jobs ).
          WHILE lv_seq >= 1.
            INSERT lt_jobs[ lv_seq ] INTO lt_stack INDEX 1.
            lv_seq = lv_seq - 1.
          ENDWHILE.
        ENDWHILE.

        CLEAR ls_tot.
        ls_tot-postingdate             = lv_from.
        ls_tot-explosionnode           = '000000'.
        ls_tot-plant                   = ls_header-plant.
        ls_tot-material                = ls_header-material.
        ls_tot-materialtype            = lv_mattype.
        CLEAR ls_tot-parentmaterial.
        ls_tot-billofmaterial          = ls_header-billofmaterial.
        ls_tot-billofmaterialvariant   = ls_header-billofmaterialvariant.
        ls_tot-billofmaterialcomponent = 'TOTAL'.
        ls_tot-bomlevel                = ' '.
        ls_tot-productdescription      = 'TOTAL'.
        ls_tot-currencycode            = lv_waers.
        " TOTAL row: orange criticality
        ls_tot-rowhighlight            = 2.
        set_qty_criticality( CHANGING cs_row = ls_tot ).
        CLEAR ls_tot-bomitemqty.
        CLEAR lt_seen.

        LOOP AT lt_hdr INTO DATA(ls_sum) FROM lv_grp_from.
          READ TABLE lt_seen WITH KEY table_line = ls_sum-billofmaterialcomponent
               TRANSPORTING NO FIELDS.
          IF sy-subrc = 0.
            CONTINUE.
          ENDIF.
          APPEND ls_sum-billofmaterialcomponent TO lt_seen.
          ls_tot-inhouseopeningstock      = ls_tot-inhouseopeningstock      + ls_sum-inhouseopeningstock.
          ls_tot-inhouseopeningstockvalue = ls_tot-inhouseopeningstockvalue + ls_sum-inhouseopeningstockvalue.
          ls_tot-vendoropeningstock       = ls_tot-vendoropeningstock       + ls_sum-vendoropeningstock.
          ls_tot-vendorprovstockvalue     = ls_tot-vendorprovstockvalue     + ls_sum-vendorprovstockvalue.
          ls_tot-openingstock             = ls_tot-openingstock             + ls_sum-openingstock.
          ls_tot-openingstocktotal        = ls_tot-openingstocktotal        + ls_sum-openingstocktotal.
          ls_tot-openingstockvalue        = ls_tot-openingstockvalue        + ls_sum-openingstockvalue.
          ls_tot-qty951                   = ls_tot-qty951                   + ls_sum-qty951.
          ls_tot-qty101                   = ls_tot-qty101                   + ls_sum-qty101.
          ls_tot-purchasevalue            = ls_tot-purchasevalue            + ls_sum-purchasevalue.
          ls_tot-qty542                   = ls_tot-qty542                   + ls_sum-qty542.
          ls_tot-qty657                   = ls_tot-qty657                   + ls_sum-qty657.
          ls_tot-qty942                   = ls_tot-qty942                   + ls_sum-qty942.
          ls_tot-qty945                   = ls_tot-qty945                   + ls_sum-qty945.
          ls_tot-qty944                   = ls_tot-qty944                   + ls_sum-qty944.
          ls_tot-qty912                   = ls_tot-qty912                   + ls_sum-qty912.
          ls_tot-qty601lo                 = ls_tot-qty601lo                 + ls_sum-qty601lo.
          ls_tot-qty161_122               = ls_tot-qty161_122               + ls_sum-qty161_122.
          ls_tot-purchasereturnvalue      = ls_tot-purchasereturnvalue      + ls_sum-purchasereturnvalue.
          ls_tot-qty541                   = ls_tot-qty541                   + ls_sum-qty541.
          ls_tot-qty601lf                 = ls_tot-qty601lf                 + ls_sum-qty601lf.
          ls_tot-qty941                   = ls_tot-qty941                   + ls_sum-qty941.
          ls_tot-qty943                   = ls_tot-qty943                   + ls_sum-qty943.
          ls_tot-qty946                   = ls_tot-qty946                   + ls_sum-qty946.
          ls_tot-qty911                   = ls_tot-qty911                   + ls_sum-qty911.
          ls_tot-qty952                   = ls_tot-qty952                   + ls_sum-qty952.
          ls_tot-inhouseclosingstock      = ls_tot-inhouseclosingstock      + ls_sum-inhouseclosingstock.
          ls_tot-inhouseclosingstockvalue = ls_tot-inhouseclosingstockvalue + ls_sum-inhouseclosingstockvalue.
          ls_tot-vendorclosingstock       = ls_tot-vendorclosingstock       + ls_sum-vendorclosingstock.
          ls_tot-vendorclosingstockvalue  = ls_tot-vendorclosingstockvalue  + ls_sum-vendorclosingstockvalue.
          ls_tot-closingstock             = ls_tot-closingstock             + ls_sum-closingstock.
          ls_tot-closingstockvalue        = ls_tot-closingstockvalue        + ls_sum-closingstockvalue.
        ENDLOOP.

        IF ls_tot-closingstockvalue IS INITIAL.
          ls_tot-closingstockvalue = ls_tot-openingstockvalue + ls_tot-purchasevalue - ls_tot-purchasereturnvalue.
        ENDIF.

        ls_tot-qtyscrap = 0.
        ls_tot-expectedclosingstock =
            ls_tot-openingstocktotal
          + ls_tot-qty951 + ls_tot-qty101 + ls_tot-qty542 + ls_tot-qty657
          + ls_tot-qty942 + ls_tot-qty945 + ls_tot-qty944 + ls_tot-qty912
          - ls_tot-qty601lo - ls_tot-qty161_122 - ls_tot-qty541 - ls_tot-qty601lf
          - ls_tot-qty941 - ls_tot-qty943 - ls_tot-qty946
          - ls_tot-qty911 - ls_tot-qty952.
        ls_tot-differenceqty = ls_tot-closingstock - ls_tot-expectedclosingstock.

        READ TABLE lt_hdr TRANSPORTING NO FIELDS
             WITH KEY plant                   = ls_tot-plant
                      material                = ls_tot-material
                      billofmaterial          = ls_tot-billofmaterial
                      billofmaterialvariant   = ls_tot-billofmaterialvariant
                      explosionnode           = '000000'
                      billofmaterialcomponent = 'TOTAL'.
        IF sy-subrc <> 0.
          INSERT ls_tot INTO lt_hdr INDEX lv_grp_from.
        ENDIF.

      ENDLOOP.

    ENDIF.

    DATA(lv_start) = lv_skip + 1.
    DATA(lv_end)   = lv_skip + lv_top.
    APPEND LINES OF lt_hdr FROM lv_start TO lv_end TO lt_hdr_page.

    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_hdr ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      io_response->set_data( lt_hdr_page ).
    ENDIF.

  ENDMETHOD.


  METHOD set_qty_criticality.
    " SAP UI.CriticalityType: 1 = Negative (red), 3 = Positive (green)
    " Same RAP pattern as RowHighlight (abap.int1 on the custom entity).
    FIELD-SYMBOLS <inc> TYPE any.
    FIELD-SYMBOLS <dec> TYPE any.

    ASSIGN COMPONENT 'INCREASEHIGHLIGHT' OF STRUCTURE cs_row TO <inc>.
    IF sy-subrc = 0.
      <inc> = 3.
    ENDIF.

    ASSIGN COMPONENT 'DECREASEHIGHLIGHT' OF STRUCTURE cs_row TO <dec>.
    IF sy-subrc = 0.
      <dec> = 1.
    ENDIF.
  ENDMETHOD.
ENDCLASS.
