@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'DD for Melting Production order confirmation'
}
define view entity ZC_MELTINGPRODORDER_CONF
  as select from ZI_MeltingProdOrder_Conf
  association [1..1] to ZI_MeltingProdOrder_Conf as _BaseEntity on $projection.MfgOrderInternalID = _BaseEntity.MfgOrderInternalID and $projection.OrderOperationInternalID = _BaseEntity.OrderOperationInternalID
{
  @EndUserText: {
    label: 'Order Internal ID', 
    quickInfo: 'Order Internal ID'
  }
  key MfgOrderInternalID,
  @EndUserText: {
    label: 'Operation Internal ID', 
    quickInfo: 'Internal Identifier of an Operation or Activity'
  }
  key OrderOperationInternalID,
  @EndUserText: {
    label: 'Manufacturing Order', 
    quickInfo: 'Manufacturing Order ID'
  }
  ManufacturingOrder,
  @EndUserText: {
    label: 'Operation or Phase', 
    quickInfo: 'Operation or Phase Number'
  }
  ManufacturingOrderOperation_2,
  @EndUserText: {
    label: 'Operation Control Profile', 
    quickInfo: 'Operation Control Profile'
  }
  OperationControlProfile,
  @EndUserText: {
    label: 'Standard Value Key', 
    quickInfo: 'Standard Value Key'
  }
  StandardWorkFormulaParamGroup,
  @EndUserText: {
    label: 'Operation Unit', 
    quickInfo: 'Operation Unit of Measure'
  }
  OperationUnit,
  @EndUserText: {
    label: 'Confirmed Yield', 
    quickInfo: 'Total Confirmed Yield'
  }
  @Semantics: {
    quantity.unitOfMeasure: 'OperationUnit'
  }
  OpTotalConfirmedYieldQty,
  @EndUserText: {
    label: 'Confirmed Scrap', 
    quickInfo: 'Total Scrap Quantity Confirmed'
  }
  @Semantics: {
    quantity.unitOfMeasure: 'OperationUnit'
  }
  OpTotalConfirmedScrapQty,
  @EndUserText: {
    label: 'Operation Quantity', 
    quickInfo: 'Operation Total Quantity'
  }
  @Semantics: {
    quantity.unitOfMeasure: 'OperationUnit'
  }
  OpPlannedTotalQuantity,
  @EndUserText: {
    label: 'Confirmed Rework', 
    quickInfo: 'Total Confirmed Rework Quantity'
  }
  @Semantics: {
    quantity.unitOfMeasure: 'OperationUnit'
  }
  OperationConfirmedReworkQty,
  @EndUserText: {
    label: 'Operation Text', 
    quickInfo: 'Manufacturing Order Operation Text'
  }
  MfgOrderOperationText,
  @EndUserText: {
    label: 'Order Type', 
    quickInfo: 'Manufacturing Order Type'
  }
  ManufacturingOrderType,
  @EndUserText: {
    label: 'Storage Location', 
    quickInfo: 'Storage Location'
  }
  StorageLocation,
  
  @EndUserText: {
      label: 'Std. Work Qty 1',
      quickInfo: 'Work Center Standard Work Quantity 1'
    }
  @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit1'
    WorkCenterStandardWorkQty1,
    
  @EndUserText: {
      label: 'Std. Work Qty Unit 1',
      quickInfo: 'Work Center Standard Work Quantity Unit 1'
    }
    WorkCenterStandardWorkQtyUnit1,
    
  @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit2'
    WorkCenterStandardWorkQty2,
    WorkCenterStandardWorkQtyUnit2,
    
  @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit3'
    WorkCenterStandardWorkQty3,
    WorkCenterStandardWorkQtyUnit3,
    
  @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit4'
    WorkCenterStandardWorkQty4,
    WorkCenterStandardWorkQtyUnit4,
    
  @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit5'
    WorkCenterStandardWorkQty5,
    WorkCenterStandardWorkQtyUnit5,
    
  @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit6'
    WorkCenterStandardWorkQty6,
    WorkCenterStandardWorkQtyUnit6,
    ProductionLine,
    AdditionalDescription,
    Product,
    ProductName,
//    StatusCode,
  _BaseEntity
}
