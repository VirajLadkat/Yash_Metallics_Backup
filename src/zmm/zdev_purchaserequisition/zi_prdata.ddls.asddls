@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for PR Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PRData
  as select from I_PurchaseRequisitionItemAPI01 as a
{
  key a.PurchaseRequisition
}
group by
  a.PurchaseRequisition
