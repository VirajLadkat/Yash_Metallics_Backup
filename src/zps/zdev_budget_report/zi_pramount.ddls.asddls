@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PR AMOUNT data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PRAMOUNT
  as select from I_PurReqnAcctAssgmtAPI01       as pr
    inner join   I_PurchaseRequisitionItemAPI01 as pritem on  pritem.PurchaseRequisition     = pr.PurchaseRequisition
                                                          and pritem.PurchaseRequisitionItem = pr.PurchaseRequisitionItem
                                                          and pritem.IsDeleted               = ''

{
  key pr.PurchaseRequisition,
      pr.WBSElementInternalID_2                                                                                                                             as WBSElementInternalID,
      pritem.PurReqnItemCurrency,
      pritem.BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      pritem.RequestedQuantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      pritem.OrderedQuantity,
      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
      pritem.PurchaseRequisitionPrice,
      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
      sum(( get_numeric_value(pritem.RequestedQuantity) - get_numeric_value(pritem.OrderedQuantity)) * get_numeric_value(pritem.PurchaseRequisitionPrice) ) as PrTotalAmount

}
group by
  pr.PurchaseRequisition,
  pr.WBSElementInternalID_2,
  pritem.PurReqnItemCurrency,
  pritem.OrderedQuantity,
  pritem.RequestedQuantity,
  pritem.BaseUnit,
  pritem.PurchaseRequisitionPrice
