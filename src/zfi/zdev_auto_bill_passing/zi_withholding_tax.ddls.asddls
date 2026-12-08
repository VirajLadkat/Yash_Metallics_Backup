@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'With holding Tax details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_WITHHOLDING_TAX
  as select from I_SupplierWithHoldingTax as Tax
  association [0..1] to I_Extendedwhldgtaxcode as _WldngRate on  _WldngRate.Country            = 'IN'
                                                             and _WldngRate.WithholdingTaxType = Tax.WithholdingTaxType
                                                             and _WldngRate.WithholdingTaxCode = Tax.WithholdingTaxCode
{
  key Tax.Supplier,
  key Tax.CompanyCode,
  key Tax.WithholdingTaxType,
      Tax.WithholdingTaxCode,
      Tax.IsWithholdingTaxSubject,
      _WldngRate.WithholdingTaxPercent / 100 as WithholdingTaxPercent
}
