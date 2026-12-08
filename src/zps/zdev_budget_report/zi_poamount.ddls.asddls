@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PO AMOUNT data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_POAMOUNT
  as select from I_PurOrdAccountAssignmentAPI01 as po
    inner join   I_PurOrdScheduleLineAPI01      as posch  on posch.PurchaseOrder = po.PurchaseOrder
    inner join   I_PurchaseOrderItemAPI01       as poitem on  poitem.PurchaseOrder                  = posch.PurchaseOrder
                                                          and poitem.PurchaseOrderItem              = posch.PurchaseOrderItem
                                                          and poitem.PurchasingDocumentDeletionCode = ''
{
  key    po.PurchaseOrder,
         po.WBSElementInternalID_2                      as WBSElementInternalID,
         poitem.DocumentCurrency,
         posch.PurchaseOrderQuantityUnit,
         @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
         posch.ScheduleLineOrderQuantity,
         @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
         posch.RoughGoodsReceiptQty,
         @Semantics.amount.currencyCode: 'DocumentCurrency'
         poitem.NetPriceAmount,
         @Semantics.amount.currencyCode: 'DocumentCurrency'
         sum( ( get_numeric_value(posch.ScheduleLineOrderQuantity) - get_numeric_value(posch.RoughGoodsReceiptQty) ) * get_numeric_value(poitem.NetPriceAmount) ) as PoTotalAmount,
        // sum( get_numeric_value(poitem.NetPriceAmount)) as PoTotalAmount,
         posch.PurchaseRequisition


}
group by
  po.WBSElementInternalID_2,
  po.PurchaseOrder,
  posch.ScheduleLineOrderQuantity,
  posch.PurchaseOrderQuantityUnit,
  posch.RoughGoodsReceiptQty,
  poitem.DocumentCurrency,
  posch.PurchaseRequisition,
  poitem.NetPriceAmount
