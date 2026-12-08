@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'interface view'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_STOCKREORDER_REPORT
  as select from ZI_StockReorder_MRP as MRP

  left outer join ZI_StockReorder_Stock    as Stock
    on  MRP.Product = Stock.Product
    and MRP.Plant   = Stock.Plant

  left outer join I_Product                as Prod
    on  Prod.Product = MRP.Product

  left outer join I_ProductDescription     as ProdDesc
    on  ProdDesc.Product  = MRP.Product
    and ProdDesc.Language = $session.system_language

   left outer join I_ProductGroupText_2     as PGText
    on  PGText.ProductGroup = Prod.ProductGroup
    and PGText.Language     = $session.system_language

  left outer join I_Plant                  as PlantMD
    on  PlantMD.Plant = MRP.Plant

{
  key MRP.Product,
  key MRP.Plant,

      MRP.MRPType,
    
      Prod.ProductGroup                   as ProductGroup,
      PGText.ProductGroupName             as ProductGroupText,
      ProdDesc.ProductDescription,
      PlantMD.PlantName,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      MRP.ReorderThresholdQuantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      MRP.MinimumLotSizeQuantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      MRP.MaximumLotSizeQuantity,

      
      MRP.BaseUnit,

      coalesce(
    Stock.MaterialBaseUnit,
    MRP.BaseUnit
) as MaterialBaseUnit
      
}
