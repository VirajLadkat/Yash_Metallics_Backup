@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billed Qty per Delivery Item'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SPLIT_BILLED_QTY
  as select from I_BillingDocumentItem as BItem
{
  key BItem.ReferenceSDDocument,
  key BItem.ReferenceSDDocumentItem,
  key BItem.BillingQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      sum(BItem.BillingQuantity) as BilledQuantity
}
where BItem.BillingDocumentType = 'F2'
  and BItem._BillingDocument.BillingDocumentIsCancelled = ''
group by
  BItem.ReferenceSDDocument,
  BItem.ReferenceSDDocumentItem,
  BItem.BillingQuantityUnit
