@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for SGST'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_DBT_NOTE_SGST
  as select from I_OperationalAcctgDocItem as ITEM2
{
  key CompanyCode,
  key AccountingDocument,
  key FiscalYear,
  key AccountingDocumentItem,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
       AmountInCompanyCodeCurrency as SGSTAmount,
      CompanyCodeCurrency

}
where
  ITEM2.TransactionTypeDetermination = 'JIS'
//group by
//  CompanyCode,
//  AccountingDocument,
//  FiscalYear,
//  CompanyCodeCurrency,
//  AmountInCompanyCodeCurrency,
//  AccountingDocumentItem
