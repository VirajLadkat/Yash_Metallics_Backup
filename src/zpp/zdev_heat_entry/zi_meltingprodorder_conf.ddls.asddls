@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DD for Melting Production order confirmation'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MeltingProdOrder_Conf
  as select from I_ManufacturingOrderOperation as a
//  association [1..1] to I_ManufacturingOrder as _ManufacturingOrder on _ManufacturingOrder.ManufacturingOrder = a.ManufacturingOrder

    left outer join I_ManufacturingOrder as b
          on b.ManufacturingOrder = a.ManufacturingOrder
          
          
   left outer join I_Product   as _Product on  _Product.Product   = b.Product
     association [0..*] to I_ProductText   as _Text  on  _Text.Product = _Product.Product

    
        association [1..1] to I_ProductionVersion as _I_ProductionVersion
          on  _I_ProductionVersion.ProductionVersion = b.ProductionVersion
          and _I_ProductionVersion.Material          = b.Material
          and _I_ProductionVersion.Plant             = b.ProductionPlant
          
//  association [0..*] to I_ManufacturingOrderStatus     as _MfgOrderStatus              on  _MfgOrderStatus.ManufacturingOrder = b.ManufacturingOrder
    
                    
{
  key a.MfgOrderInternalID,
  key a.OrderOperationInternalID,
      a.ManufacturingOrder,
      a.ManufacturingOrderOperation_2,
      a.StandardWorkFormulaParamGroup,
      a.OperationUnit,
      a.Plant,
      a.ProductionUnit,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      a.OpTotalConfirmedYieldQty,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      a.OpTotalConfirmedScrapQty,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      a.OpPlannedTotalQuantity,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      a.OperationConfirmedReworkQty,
      @Semantics.quantity.unitOfMeasure: 'OperationUnit'
      a.OpTotalConfirmedYieldQty + a.OpTotalConfirmedScrapQty as TConfirmQty,
      a.MfgOrderOperationText,
      a.ManufacturingOrderType,
      a.OperationConfirmation,
      a.NumberOfOperationConfirmations,
      a.WorkCenterInternalID,
      a.OperationControlProfile,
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
      a.WorkCenterStandardWorkQty6,
      a.WorkCenterStandardWorkQtyUnit1,
      a.WorkCenterStandardWorkQtyUnit2,
      a.WorkCenterStandardWorkQtyUnit3,
      a.WorkCenterStandardWorkQtyUnit4,
      a.WorkCenterStandardWorkQtyUnit5,
      a.WorkCenterStandardWorkQtyUnit6,
      b.StorageLocation,
      b.Material,
      _I_ProductionVersion.ProductionLine,
      _Product.YY1_AdditionalDescript_PRD as AdditionalDescription,
      _Product.Product,
      _Text.ProductName
//      _MfgOrderStatus.StatusCode
      

}

