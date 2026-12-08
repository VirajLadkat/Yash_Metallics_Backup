@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Subcon Challan Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BILLINGDOC
  as select from I_BillingDocumentItem
{
  key BillingDocument,
  key BillingDocumentItem,
      ReferenceSDDocument,
      ReferenceSDDocumentItem
}
where BillingDocumentType = 'JSN'
