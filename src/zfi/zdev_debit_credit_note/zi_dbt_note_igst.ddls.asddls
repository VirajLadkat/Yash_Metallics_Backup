

                ////// SUPPLIER DEBIT NOTE IGST 102889 ////////
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for iGST'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_DBT_NOTE_IGST
  as select from I_OperationalAcctgDocItem as ITEM3
{
  key CompanyCode,
  key AccountingDocument,
  key FiscalYear,
  key AccountingDocumentItem,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
       AmountInCompanyCodeCurrency  as IGSTAmount,
      CompanyCodeCurrency
}
where
  ITEM3.TransactionTypeDetermination = 'JII'
//group by
//  CompanyCode,
//  AccountingDocument,
//  FiscalYear,
//  CompanyCodeCurrency,
//  AmountInCompanyCodeCurrency,
//  AccountingDocumentItem
