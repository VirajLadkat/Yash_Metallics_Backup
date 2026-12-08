@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Analytical-2 Dashboard Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AnalyticalPP2
  as select from    I_MaterialDocumentItem_2 as matdoc

    left outer join I_Product                as product on product.Product = matdoc.Material
    
    left outer join I_Plant as plant on plant.Plant = matdoc.Plant
{
  key matdoc.MaterialDocumentYear,
  key matdoc.MaterialDocument,
  key matdoc.MaterialDocumentItem,
      matdoc.Material,
      matdoc.Plant,
      matdoc.GoodsMovementType,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      matdoc.QuantityInBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      matdoc.QuantityInEntryUnit,
      matdoc.PostingDate,
      matdoc.OrderID,
      matdoc._ManufacturingOrder.ManufacturingOrderType,
      matdoc._ManufacturingOrder._MfgOrderType._Text.ManufacturingOrderTypeName,
      matdoc.MaterialBaseUnit,
      matdoc.EntryUnit,

      product.ProductType,
      product.ProductGroup,
      product._ProductGroupText.MaterialGroupName,
      
      plant.PlantName

}
where
      matdoc.OrderID           != ''
  and matdoc.GoodsMovementType =  '261'
