@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'D'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PRODUCTIONORDER_HDR
  as select from I_ManufacturingOrderOperation as a
{
    key a.ManufacturingOrder,
    key a.OrderOperationInternalID,
        a.ManufacturingOrderType,
        a.ManufacturingOrderOperation_2,
        a.Plant,
        a.MfgOrderOperationText,
        a.MfgOrderInternalID as OrderInternalBillOfOperations,
        a.ManufacturingOrderOperation,
        a.WorkCenterInternalID as WorkCenter,
        a.WorkCenterStandardWorkQtyUnit1,
        a.WorkCenterStandardWorkQtyUnit2,
        a.WorkCenterStandardWorkQtyUnit3,
        a.WorkCenterStandardWorkQtyUnit4,
        a.WorkCenterStandardWorkQtyUnit5,
        a.WorkCenterStandardWorkQtyUnit6,
         @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit1'
        a.WorkCenterStandardWorkQty1,

        @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit2'
        a.WorkCenterStandardWorkQty2,

        @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit3'
        a.WorkCenterStandardWorkQty3,

        @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit4'
        a.WorkCenterStandardWorkQty4,

        @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit5'
        a.WorkCenterStandardWorkQty5,

        @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit6'
        a.WorkCenterStandardWorkQty6
       
        
}
