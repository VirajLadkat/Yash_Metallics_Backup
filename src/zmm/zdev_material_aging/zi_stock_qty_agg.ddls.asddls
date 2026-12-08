@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for  Aggregated Stock Quantity'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_STOCK_QTY_AGG 
 with parameters
    p_selectiondate : abap.dats
as select from I_MaterialStock_2
{
  key Material                                as Product,
  key Plant                                    as Plant,
  key StorageLocation                          as StorageLocation,
      MaterialBaseUnit                        as MaterialBaseUnit,
      
//      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
//      sum( MatlWrhsStkQtyInMatlBaseUnit )     as StockQty
@Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
cast( sum( MatlWrhsStkQtyInMatlBaseUnit ) as abap.quan( 13, 3 ) ) as StockQty
}
where InventorySpecialStockType is initial
  and Material                   is not initial
  and MatlDocLatestPostgDate    <= $parameters.p_selectiondate
group by Material, Plant, StorageLocation, MaterialBaseUnit
