CLASS zcl_manual_cbo_insert DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.



CLASS ZCL_MANUAL_CBO_INSERT IMPLEMENTATION.


  METHOD if_oo_adt_classrun~main.

    DATA:
      lv_uuid TYPE sysuuid_x16,
      ls_data TYPE zdt_usage_dec.

    "Delete existing records (optional)
*    DELETE FROM zdt_usage_dec.

    "Generate UUID
    TRY.
        lv_uuid = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        out->write( 'Error generating UUID' ).
        RETURN.
    ENDTRY.

    "Fill hardcoded data
    ls_data-client                 = sy-mandt.
    ls_data-uiid                   = lv_uuid.
    ls_data-srno                   = 1.
    ls_data-inspectionlot          = '000000123456'.
    ls_data-material               = 'RM00000001'.
    ls_data-plant                  = '1001'.

    ls_data-createdat              = '20260701'.
    ls_data-createdby              = 'viraj'.
    ls_data-lastchangedat          = '20260701'.
    ls_data-lastchangedby          = 'viraj'.
    ls_data-locallastchangedat     = '20260701'.

    ls_data-materialname           = 'Test Material'.
    ls_data-lotqty                 = 100.
    ls_data-unreststockstoragelocation = 'UR01'.
    ls_data-udcode                 = 'A1'.
    ls_data-udcodevaluation        = 'ACCEPT'.
    ls_data-machiningrejection     = '5'.
    ls_data-castingrejection       = '10'.
    ls_data-customerrejection      = '2'.
    ls_data-foundryrejection       = '1'.
    ls_data-productiondate         = sy-datum.
    ls_data-remark                 = 'Test Entry'.
    ls_data-reworkreturnstorelocation = 'RW01'.
    ls_data-scrapstock             = 20.
    ls_data-corerejection          = '0'.
    ls_data-reworkreturn           = '15'.
    ls_data-scrapstoragelocation   = 'SC01'.
    ls_data-udcodegroup            = 'UD01'.
    ls_data-tourestricteduse       = 'YES'.

    INSERT zdt_usage_dec FROM @ls_data.

    IF sy-subrc = 0.
      COMMIT WORK.
      out->write( 'Record inserted successfully.' ).
    ELSE.
      ROLLBACK WORK.
      out->write( 'Insert failed.' ).
    ENDIF.

  ENDMETHOD.
ENDCLASS.
