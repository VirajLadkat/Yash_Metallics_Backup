@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'WIP Report Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@UI.headerInfo: {
  typeName:       'WIP Report',
  typeNamePlural: 'WIP Reports',
  title: {
    type:  #STANDARD,
    value: 'ManufacturingOrder'
  },
  description: {
    type:  #STANDARD,
    value: 'ProductDescription'
  }
}
define root view entity ZC_WIP_REPORT
  provider contract transactional_query
  as projection on ZI_WIP_REPORT
{
  key MfgOrderInternalID,
  key OrderOperationInternalID,
      @EndUserText.label: 'Manufacturing Order'
      ManufacturingOrder,
      @EndUserText.label: 'Operation No'
      ManufacturingOrderOperation_2,
      @EndUserText.label: 'Order Type'
      ManufacturingOrderType,
      @EndUserText.label: 'MRP Controller'
      MRPController,
      @EndUserText.label: 'Operation Description'
      MfgOrderOperationText,
      @EndUserText.label: 'Plant'
      Plant,
      @EndUserText.label: 'Operation Qty'
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpPlannedTotalQuantity,
      @EndUserText.label: 'Confirmed Qty'
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpTotalConfirmedYieldQty,
      @EndUserText.label: 'Scrap Qty'
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      OpTotalConfirmedScrapQty,
      @EndUserText.label: 'WIP Quantity'
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      WIPQuantity,
      @EndUserText.label: 'Production Unit'
      ProductionUnit,
      @EndUserText.label: 'Unit'
      OperationUnit,
      @EndUserText.label: 'Plant'
      Plant_1,
      @EndUserText.label: 'Plant Name'
      PlantName,
      @EndUserText.label: 'MRP Controller Name'
      MRPControllerName,
      @EndUserText.label: 'Material'
      Product,
      @EndUserText.label: 'Planned Order'
      PlannedOrder,
      @EndUserText.label: 'Additional Description'
      YY1_AdditionalDescript_PRD,
      @EndUserText.label: 'Material Description'
      ProductDescription,
      @EndUserText.label: 'Order Type'
      ManufacturingOrderType_1,
      @EndUserText.label: 'Order Type Text'
      ManufacturingOrderTypeName,
      @EndUserText.label: 'Last Change Date'
      LastChangeDate,
      @EndUserText.label: 'Order Creation Date'
      MfgOrderCreationDate,
      @EndUserText.label: 'Planned Start Date'
      MfgOrderPlannedStartDate,
      @EndUserText.label: 'Planned Release Date'
      MfgOrderPlannedReleaseDate,
      @EndUserText.label: 'Actual Start Date'
      MfgOrderActualStartDate,
      @EndUserText.label: 'Actual Release Date'
      MfgOrderActualReleaseDate
}
