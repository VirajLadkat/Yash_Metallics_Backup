@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Analytical-5 Dashboard Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AnalyticalPP5 as select from I_ManufacturingOrder as mfgorder
{
    key mfgorder.ManufacturingOrder,
    mfgorder.ManufacturingOrderText,
    mfgorder.ManufacturingOrderType,
    mfgorder.Product,
    mfgorder.MRPController,
    mfgorder.ProductionPlant,
    @Semantics.quantity.unitOfMeasure: 'ProductionUnit'
    mfgorder.MfgOrderPlannedTotalQty,
    mfgorder.ProductionUnit,
    mfgorder._Product.ProductType,
    mfgorder._Product.ProductGroup,
    mfgorder._Product._MaterialText.ProductDescription    
}
