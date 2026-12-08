@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Analytical-1 Dashboard Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AnalyticalPP1
  as select from    I_MfgOrderConfirmation        as mfgorderconfirm

    left outer join I_WorkCenter                  as workcenter on workcenter.WorkCenterInternalID = mfgorderconfirm.WorkCenterInternalID

    left outer join I_ManufacturingOrderOperation as mfgorderop on  mfgorderop.ManufacturingOrder            = mfgorderconfirm.ManufacturingOrder
                                                                and mfgorderop.ManufacturingOrderOperation_2 = mfgorderconfirm.ManufacturingOrderOperation_2
                                                                and (
                                                                   mfgorderop.OperationControlProfile        = 'YBP3'
                                                                   or mfgorderop.OperationControlProfile     = 'ZBP3'
                                                                 )

    left outer join I_ManufacturingOrder          as mfgorder   on mfgorder.ManufacturingOrder = mfgorderop.ManufacturingOrder
    
    left outer join I_Product                     as product    on product.Product = mfgorder.Product
{
  key mfgorderconfirm.MfgOrderConfirmationGroup,
  key mfgorderconfirm.MfgOrderConfirmation,
      mfgorderconfirm.ConfirmationText,
      mfgorderconfirm.ManufacturingOrder,
      mfgorderconfirm.ManufacturingOrderOperation_2,
      mfgorderconfirm.ManufacturingOrderType,
      mfgorderconfirm.IsFinalConfirmation,
      mfgorderconfirm.FinalConfirmationType,
      mfgorderconfirm.IsReversed,
      mfgorderconfirm.IsReversal,
      mfgorderconfirm.Plant,
      mfgorderconfirm.ConfirmationUnit,
      @Semantics.quantity.unitOfMeasure: 'ConfirmationUnit'
      mfgorderconfirm.ConfirmationYieldQuantity,
      @Semantics.quantity.unitOfMeasure: 'ConfirmationUnit'
      mfgorderconfirm.ConfirmationScrapQuantity,
      mfgorderconfirm._MfgOrder.Product,
      mfgorderconfirm._MfgOrder.MRPController,
      mfgorderconfirm._MfgOrder.ProductionSupervisor,
      mfgorderconfirm._MfgOrder.ProductionSchedulingProfile,
      mfgorderconfirm._MfgOrder._Product.ProductGroup,
      mfgorderconfirm.WorkCenterInternalID,
      mfgorderconfirm._MfgOrder.ProductionPlant,
      mfgorderconfirm.WorkCenterTypeCode,
      mfgorderconfirm._MfgOrder._MaterialText.ProductName,
      mfgorderconfirm._MfgOrder._MfgOrderType._Text.ManufacturingOrderTypeName,
      mfgorderconfirm._MfgOrder._MRPController.MRPControllerName,
      mfgorderconfirm._MfgOrder._PlanningPlant.PlantName,
      @Semantics.quantity.unitOfMeasure: 'ProductionUnit'
      mfgorderconfirm._MfgOrder.MfgOrderPlannedTotalQty,
      mfgorderconfirm._MfgOrder.ProductionUnit,
      mfgorderconfirm.PostingDate,

      workcenter.WorkCenter,
      workcenter.Plant as Plant_1,
      workcenter.WorkCenterResponsible,

      mfgorderop.OperationControlProfile,
      
      product.ProductType
}
where
      mfgorderconfirm.IsReversed = ''
  and mfgorderconfirm.IsReversal = ''
