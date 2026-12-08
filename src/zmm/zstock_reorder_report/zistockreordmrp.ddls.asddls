@AbapCatalog.sqlViewName: 'ZISTOCKREORDMRP'
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Stock Reorder - Product Plant MRP Data'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view ZI_StockReorder_MRP
  as select from I_ProductPlantMRP as MRP
{
  key MRP.Product,
  key MRP.Plant,

      MRP.MRPType,
      MRP.ReorderThresholdQuantity,
      MRP.MinimumLotSizeQuantity,
      MRP.MaximumLotSizeQuantity,
      MRP.BaseUnit
}
where
  MRP.MRPArea = ''   -- plant-level MRP area only, not sub-MRP areas
