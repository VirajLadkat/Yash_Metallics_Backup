
                //////  SUPPLIER DEBIT NOTE CGST 102889 /////
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for CGST'
@Metadata.ignorePropagatedAnnotations: true
define view entity zi_dbt_note_cgst
  as select from I_OperationalAcctgDocItem as item1
{
  key CompanyCode,
  key AccountingDocument,
  key FiscalYear,
  key cast( cast( TaxItemAcctgDocItemRef as abap.char(3)) as abap.numc(3) ) as TaxItemAcctgDocItemRef,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      AmountInCompanyCodeCurrency                                           as CGSTAmount,
      CompanyCodeCurrency
}
where
  TransactionTypeDetermination = 'JIC'
//group by
//  CompanyCode,
//  AccountingDocument,
//  FiscalYear,
//  CompanyCodeCurrency,
//  AmountInCompanyCodeCurrency,
//  AccountingDocumentItem
