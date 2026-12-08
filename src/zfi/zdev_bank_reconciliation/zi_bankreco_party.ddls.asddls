@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Reco - Customer/Supplier Document'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BANKRECO_PARTY
  as select from I_OperationalAcctgDocItem as p
{
  key p.CompanyCode,
  key p.AccountingDocument,
  key p.FiscalYear,
      max( p.Customer ) as Customer,
      max( p.Supplier ) as Supplier
}
group by
  p.CompanyCode,
  p.AccountingDocument,
  p.FiscalYear
