@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'WIP Report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_WIP_REPORT
  as select from I_ManufacturingOrderOperation
{
  key MfgOrderInternalID,
  key OrderOperationInternalID,
      ManufacturingOrder,
      ManufacturingOrderOperation_2,
      ManufacturingOrderType,
      MRPController,
      MfgOrderOperationText,
      Plant,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpPlannedTotalQuantity,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpTotalConfirmedYieldQty,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpTotalConfirmedScrapQty,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpPlannedTotalQuantity - ( OpTotalConfirmedYieldQty + OpTotalConfirmedScrapQty )       as WIPQuantity,
      ProductionUnit,
      OperationUnit,
      _Plant.Plant                                                                           as Plant_1,
      _Plant.PlantName,
      _MRPController.MRPControllerName,
      _ManufacturingOrder.Product                                                            as Product,
      _ManufacturingOrder.PlannedOrder,
      _ManufacturingOrder._Product.YY1_AdditionalDescript_PRD,
      _ManufacturingOrder._Product._Text[1: Language = $session.system_language].ProductName as ProductDescription,
      _MfgOrderType.ManufacturingOrderType                                                   as ManufacturingOrderType_1,
      _MfgOrderType._Text.ManufacturingOrderTypeName,
      _ManufacturingOrder.LastChangeDate,
      _ManufacturingOrder.MfgOrderCreationDate,
      _ManufacturingOrder.MfgOrderPlannedStartDate,
      _ManufacturingOrder.MfgOrderPlannedReleaseDate,
      _ManufacturingOrder.MfgOrderActualStartDate,
      _ManufacturingOrder.MfgOrderActualReleaseDate
}
