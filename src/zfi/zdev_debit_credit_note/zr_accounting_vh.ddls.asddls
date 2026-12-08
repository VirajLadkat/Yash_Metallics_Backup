@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Accouting Document VH'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_ACCOUNTING_VH
  as select distinct from ZI_DBT_NOTE as DebitHelp
{
  key DebitHelp.AccountingDocument

}
