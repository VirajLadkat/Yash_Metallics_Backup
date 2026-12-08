@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ScrapTransUnStock2API Data Definitions'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ScrapTransUnStock2
  as select from I_StockQuantityCurrentValue_2( P_DisplayCurrency: 'INR' ) as a
  //  as _b on  _b.Product = a.Product
  //                                                         and _b.Plant   = a.Plant
{
  key    a.Product,
  key    a.Plant,
  key    a.StorageLocation,
         //      a.AlternativeUnit,
         @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
         a.MatlWrhsStkQtyInMatlBaseUnit,
         a.MaterialBaseUnit
}
where
      a.InventoryStockType        = '07'
  and a.InventorySpecialStockType is initial
  and a.ValuationAreaType         = '1'
