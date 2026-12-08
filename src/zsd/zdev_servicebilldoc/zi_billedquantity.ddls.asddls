@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Billed Qty'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BilledQuantity 
  as select from I_BillingDocumentItem as BItem
  
  left outer join I_BillingDocument as b 
  on b.BillingDocument = BItem.BillingDocument
{
  key BItem.SalesDocument,
  key BItem.SalesDocumentItem,
  key BItem.BillingQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      sum(BItem.BillingQuantity) as BilledQuantity
}
where BItem.BillingDocumentType = 'F2'
  and BItem._BillingDocument.BillingDocumentIsCancelled = ''
  and b.BillingDocumentIsTemporary = ''

group by
  BItem.SalesDocument,
  BItem.SalesDocumentItem,
  BItem.BillingQuantityUnit
