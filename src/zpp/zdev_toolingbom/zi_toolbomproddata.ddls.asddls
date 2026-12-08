@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tooling BOM Product Data data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_TOOLBOMPRODDATA
  as select from    I_ProductPlantBasic  as a
    left outer join I_Product            as _prd on _prd.Product = a.Product
    left outer join I_ProductGroupText_2 as _grp on _grp.ProductGroup = _prd.ProductGroup
{
  key     a.Product,
  key     a.Plant,
  key     a._Product.ProductGroup,
          @Semantics.quantity.unitOfMeasure: 'BaseUnit'
          a.MinimumLotSizeQuantity,
          @Semantics.quantity.unitOfMeasure: 'BaseUnit'
          a.MaximumLotSizeQuantity,
          @Semantics.quantity.unitOfMeasure: 'BaseUnit'
          a.SafetyStockQuantity,
          a.GoodIssueProcessingDays,
          a.PlannedDeliveryDurationInDays,
          a.BaseUnit,
          _grp.ProductGroupName,
          _grp.ProductGroupText

}
