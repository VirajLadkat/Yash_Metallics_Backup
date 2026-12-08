@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BUDGET LINE REPORT CDS-2'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BudgetRep_PO
  as select from    I_PurchaseOrderItemAPI01       as poitem

    left outer join I_PurchaseOrderAPI01           as po          on po.PurchaseOrder = poitem.PurchaseOrder

    left outer join I_PurchaseOrderHistoryAPI01    as pohist      on  pohist.PurchaseOrder     = poitem.PurchaseOrder
                                                                  and pohist.PurchaseOrderItem = poitem.PurchaseOrderItem
  //  //                                                             and (
  //  //                                                                pohist.GoodsMovementType    = '101'
  //  //                                                                or pohist.GoodsMovementType = '102'
  //  //                                                              )

    left outer join I_PurOrdAccountAssignmentAPI01 as puracc      on  puracc.PurchaseOrder     = poitem.PurchaseOrder
                                                                  and puracc.PurchaseOrderItem = poitem.PurchaseOrderItem

    left outer join I_PurOrdScheduleLineAPI01      as purschedule on  purschedule.PurchaseOrder     = poitem.PurchaseOrder
                                                                  and purschedule.PurchaseOrderItem = poitem.PurchaseOrderItem

{
  key puracc.PurchaseOrder,
  key poitem.PurchaseOrderItem,
      poitem.PurchaseOrderItemText,
      poitem.DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      poitem.NetPriceAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      poitem.NetAmount,

      puracc.WBSElementInternalID_2,

      pohist.PurchasingHistoryDocument,
      pohist.GoodsMovementType,
      pohist.CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      pohist.PurOrdAmountInCompanyCodeCrcy,
      pohist.DebitCreditCode as GRNIndicator,
      
      purschedule.PurchaseOrderQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      purschedule.ScheduleLineOrderQuantity,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      purschedule.RoughGoodsReceiptQty,


      po.Supplier
      //
      //      matdoc.MaterialDocument,
      //      matdoc.MaterialBaseUnit,
      //      @Semantics.quantity.unitOfMeasure: 'materialbaseunit'
      //      matdoc.QuantityInBaseUnit,
      //      matdoc.EntryUnit,
      //      @Semantics.quantity.unitOfMeasure: 'entryunit'
      //      matdoc.QuantityInEntryUnit

}
//where
//     pohist.GoodsMovementType = '101'
//  or pohist.GoodsMovementType = '102'
