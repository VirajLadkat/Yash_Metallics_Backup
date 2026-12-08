@EndUserText.label: 'Inventory Analysis Components'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_QUAN_TRAN_QUERY'
define custom entity ZCE_QUAN_TRAN_COMP
{
  key PostingDate : budat;
  key Plant : werks_d;
  key Material : matnr;
  key BillOfMaterial : abap.char(8);
  key BillOfMaterialComponent : matnr;
  BOMLevel : abap.int4;
  BOMItemQty : abap.dec(13,3);
  OpeningStock : abap.dec(13,3);
  ClosingStock : abap.dec(13,3);
  ExpectedClosingStock : abap.dec(13,3);
  DifferenceQty : abap.dec(13,3);
}
