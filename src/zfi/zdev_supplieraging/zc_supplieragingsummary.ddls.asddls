@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Aging Summary'
@Metadata.ignorePropagatedAnnotations: false
@Metadata.allowExtensions: true
define view entity ZC_SupplierAgingSummary
  as select from ZI_SupplierAgingSummary

  association [0..*] to ZC_SupplierAgingDetail as _Details
    on $projection.Supplier = _Details.Supplier
{
  key Supplier,

      SupplierName,
      TotalOutstanding,
      Amt_NotDue,
      Amt_0_30,
      Amt_31_60,
      Amt_61_90,
      Amt_91_120,
      Amt_121_150,
      Amt_151_180,
      Amt_181_210,
      Amt_210_Plus,

      _Details
}
