CLASS zcl_zqa32 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
  INTERFACES if_oo_adt_classrun.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCL_ZQA32 IMPLEMENTATION.


method if_oo_adt_classrun~main.
*DELETE FROM zdt_asn.
*DELETE FROM zdt_usage_dec
*  WHERE plant = '3001'
*    AND (
*         inspectionlot = '010000000635'
**      OR approvestatus = '010000000125'
**      OR inspectionlot = '010000000126'
*    ).

COMMIT WORK.
ENDMETHOD.
ENDCLASS.
