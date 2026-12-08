@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Clearing Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ClearingData as select from I_OplAcctgDocItemClrgHist as a
{

  key  a.ClearedAccountingDocument,
  key  a.ClearingAccountingDocument,
  key  a.ClearingCompanyCode
}
