@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Deliveries in Billing Due List'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SPLIT_DUE_DELIVERY
  as select from I_BillingDueListItem as dueList
{
  key dueList.ReferenceSDDocument
}
where dueList.ReferenceSDDocumentCategory = 'J'
  and dueList.ReferenceSDDocumentType     = 'LF'
  and dueList.BillingDocumentType         = 'F2'
group by
  dueList.ReferenceSDDocument
