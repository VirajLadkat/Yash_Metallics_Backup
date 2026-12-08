@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Reco Accounting Doc Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BANKRECO_DETAILS
  as select from I_OperationalAcctgDocItem as a
  association [0..*] to I_OutgoingCheck as _ogc on _ogc.PaymentDocument = a.AccountingDocument
  
{
  key a.CompanyCode,
  key a.AccountingDocument,
  key a.FiscalYear,
  key a.AccountingDocumentItem,
      a.ClearingDate,
      a.DebitCreditCode,
      a.Supplier,
      a.Customer,
      a.PostingDate,
      a.DocumentDate,
      a.HouseBank,
      a.HouseBankAccount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.AmountInTransactionCurrency,
      a._Supplier.SupplierName,
      a._Customer.CustomerName,
      a.TransactionCurrency,
      a.AssignmentReference,
      a.BusinessPlace,
      a.AccountingDocumentType,
      a.GLAccount,
      a._GLAccountInCompanyCode._Text.GLAccountName,
      a.ChartOfAccounts,
      a.ClearingJournalEntry,
      a.ClearingJournalEntryFiscalYear,
      a.CostCenter,
      a.ControllingArea,
      @Semantics.amount.currencyCode: 'BalanceTransactionCurrency'
      a.AmountInBalanceTransacCrcy,
      a.BalanceTransactionCurrency,
      a.ClearingCreationDate,
      a._JournalEntry.ReverseDocument,
      a._JournalEntry.ReverseDocumentFiscalYear,
      a._JournalEntry.IsReversed,
      a._JournalEntry.AccountingDocumentHeaderText,
      a._JournalEntry.DocumentReferenceID,
      a.DocumentItemText,
      _ogc.OutgoingCheque,
      _ogc.ChequeVoidReason,
      _ogc.VoidedChequeUsage,
      _ogc.ChequeStatus
}
where
  (
       a.AccountingDocumentType = 'KZ'
    or a.AccountingDocumentType = 'DZ'
    or a.AccountingDocumentType = 'VA'
    or a.AccountingDocumentType = 'CA'
    or a.AccountingDocumentType = 'CJ'
    or a.AccountingDocumentType = 'JV'
    or a.AccountingDocumentType = 'TD'
    or a.AccountingDocumentType = 'UE'
  )
