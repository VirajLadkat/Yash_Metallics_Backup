@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_ORDER_OPERATION data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ORDER_OPERATION
  as select from    I_ManufacturingOrderOperation as mordoper
    left outer join I_ManufacturingOrder          as mord on mord.ManufacturingOrder = mordoper.ManufacturingOrder
    left outer join I_Plant                       as plt  on plt.Plant = mordoper.Plant
    left outer join I_ProductDescription_2        as prd  on prd.Product = mord.Product
    left outer join I_Product as prdbasic on prdbasic.Product = mord.Product
{
  key    mordoper.ManufacturingOrder,
  key    mordoper.ManufacturingOrderOperation_2,
         mordoper.MfgOrderOperationText,
         mordoper.OperationUnit,
         @Semantics.quantity.unitOfMeasure: 'OperationUnit'
         mordoper.OpPlannedTotalQuantity,
         @Semantics.quantity.unitOfMeasure: 'OperationUnit'
         mordoper.OpTotalConfirmedYieldQty,
         @Semantics.quantity.unitOfMeasure: 'OperationUnit'
         mordoper.OpTotalConfirmedScrapQty,
         cast( cast(mordoper.OpTotalConfirmedYieldQty as abap.dec(15,3)) + cast(mordoper.OpTotalConfirmedScrapQty as abap.dec(15,3)) as abap.dec(15,3))                                                            as zConfirmQuantity,
         cast(cast(mordoper.OpPlannedTotalQuantity as abap.dec(15,3)) - (cast(mordoper.OpTotalConfirmedYieldQty as abap.dec(15,3)) + cast(mordoper.OpTotalConfirmedScrapQty as abap.dec(15,3))) as abap.dec(15,3)) as OpenQuantity,
         mordoper.Plant,
         plt.PlantName,
         mord.Product,
         prd.ProductDescription,
         prdbasic.YY1_AdditionalDescript_PRD,
         mordoper.StandardWorkFormulaParamGroup

}
where
  cast( cast( mordoper.OpPlannedTotalQuantity as abap.dec(15,3) )
            - ( cast( mordoper.OpTotalConfirmedYieldQty as abap.dec(15,3) )
              + cast( mordoper.OpTotalConfirmedScrapQty as abap.dec(15,3) ) )
            as abap.dec(15,3) ) > 0
