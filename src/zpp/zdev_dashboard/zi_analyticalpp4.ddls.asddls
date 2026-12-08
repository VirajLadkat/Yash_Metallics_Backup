@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Analytical-4 Dashboard Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AnalyticalPP4 as select from I_InspectionLot as insplot
{
    key insplot.InspectionLot,
    insplot.Material,
    insplot.Plant,
    insplot.ManufacturingOrder,
    @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
    insplot.InspectionLotQuantity,
    insplot.InspectionLotHasUsageDecision,
    insplot.InspLotIsStockPostingCompleted,
    insplot.MatlDocLatestPostgDate,
    @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
    insplot.InspLotQtyToFree,
    @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
    insplot.InspLotQtyToBlocked,
    @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
    insplot.InspLotQtyToReserves,
    insplot.InspLotUsageDecisionTool,
    insplot.InspectionLotQuantityUnit,
    insplot.InspectionLotCreatedOn
}
where insplot.ManufacturingOrder != ''
