CLASS lhc_zrsaveboxinvc DEFINITION INHERITING FROM cl_abap_behavior_handler.

  PRIVATE SECTION.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      REQUEST requested_authorizations FOR ZrSaveboxinvC RESULT result.

    METHODS generateboxes FOR MODIFY
      IMPORTING keys FOR ACTION ZrDtsaveboxinv~generateboxes RESULT result.

    METHODS get_instance_features FOR INSTANCE FEATURES
      keys REQUEST requested_features FOR ZrDtsaveboxinv RESULT result.

ENDCLASS.

CLASS lhc_zrsaveboxinvc IMPLEMENTATION.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD generateboxes.

  "------------------------------------------------------------
  " 1. Read requested header records
  "------------------------------------------------------------
  READ ENTITIES OF zr_dtsaveboxinv IN LOCAL MODE
    ENTITY zrdtsaveboxinv
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(header)
    FAILED FINAL(header_failed).

  IF header IS INITIAL.
    RETURN.
  ENDIF.


  "------------------------------------------------------------
  " 2. Read existing child records
  "------------------------------------------------------------
  READ ENTITIES OF zr_dtsaveboxinv IN LOCAL MODE
    ENTITY zrdtsaveboxinv BY \_childs
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT DATA(existing_childs).


  "------------------------------------------------------------
  " 3. Delete existing child records
  "    This prevents duplicate boxes when Generate Boxes
  "    is executed again.
  "------------------------------------------------------------
  IF existing_childs IS NOT INITIAL.

    MODIFY ENTITIES OF zr_dtsaveboxinv IN LOCAL MODE
      ENTITY zrsaveboxinvc
      DELETE FROM CORRESPONDING #( existing_childs )
      FAILED   DATA(del_failed)
      REPORTED DATA(del_reported).

  ENDIF.


  "------------------------------------------------------------
  " 4. Generate boxes for each header
  "------------------------------------------------------------
  LOOP AT header INTO DATA(gfs_header).

    IF gfs_header-no_of_boxes IS INITIAL.
      CONTINUE.
    ENDIF.


    "Table for CREATE BY association
    DATA lt_childs TYPE TABLE FOR CREATE zr_dtsaveboxinv\_childs.

    CLEAR lt_childs.


    "----------------------------------------------------------
    " Create required number of box records
    "----------------------------------------------------------
    DO gfs_header-no_of_boxes TIMES.

      DATA(lv_boxsrno) = sy-index.


      APPEND VALUE #(

        "Parent key
        uuid    = gfs_header-uuid
        invoice = gfs_header-invoice

        "Child table
        %target = VALUE #(
          (

            %cid = |BOX-{ lv_boxsrno }|

            invoice     = gfs_header-invoice
            boxquantity = 0
            itemweight  = 0
            boxweight   = 0
            packingno   = 0
            netweight   = 0
            grossweight = 0


            "Control fields
            %control-invoice     = if_abap_behv=>mk-on
            %control-boxname     = if_abap_behv=>mk-on
            %control-boxserialno = if_abap_behv=>mk-on
            %control-boxquantity = if_abap_behv=>mk-on
            %control-itemweight  = if_abap_behv=>mk-on
            %control-boxweight   = if_abap_behv=>mk-on
            %control-packingno   = if_abap_behv=>mk-on
            %control-netweight   = if_abap_behv=>mk-on
            %control-grossweight = if_abap_behv=>mk-on

          )
        )

      ) TO lt_childs.

    ENDDO.


    "----------------------------------------------------------
    " 5. Create all child boxes in one EML call
    "----------------------------------------------------------
    MODIFY ENTITIES OF zr_dtsaveboxinv IN LOCAL MODE
      ENTITY zrdtsaveboxinv
      CREATE BY \_childs FROM lt_childs
      MAPPED   DATA(mapped1)
      FAILED   DATA(failed1)
      REPORTED DATA(reported1).

  ENDLOOP.


  "------------------------------------------------------------
  " 6. Read updated header
  "------------------------------------------------------------
  READ ENTITIES OF zr_dtsaveboxinv IN LOCAL MODE
    ENTITY zrdtsaveboxinv
    ALL FIELDS
    WITH CORRESPONDING #( keys )
    RESULT FINAL(header_1).


  "------------------------------------------------------------
  " 7. Return result
  "------------------------------------------------------------
  result = VALUE #(
    FOR ls_header IN header_1
    (
      %tky   = ls_header-%tky
      %param = ls_header
    )
  ).

ENDMETHOD.
  METHOD get_instance_features.
  ENDMETHOD.

ENDCLASS.


CLASS lhc_zr_dtsaveboxinv DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING
        REQUEST requested_authorizations FOR ZrDtsaveboxinv
      RESULT result.
ENDCLASS.

CLASS lhc_zr_dtsaveboxinv IMPLEMENTATION.
  METHOD get_global_authorizations.
  ENDMETHOD.
ENDCLASS.

