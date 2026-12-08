@AbapCatalog.sqlViewName: 'ZISTOCKREORDSTK'
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Stock Reorder - Aggregated Stock Qty'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view ZI_StockReorder_Stock
  as select from I_MaterialStock_2
{
  key Material  as Product,
  key Plant,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum( MatlWrhsStkQtyInMatlBaseUnit ) as Stock,

      @Semantics.unitOfMeasure: true
      MaterialBaseUnit
}
group by
  Material,
  Plant,
  MaterialBaseUnit
