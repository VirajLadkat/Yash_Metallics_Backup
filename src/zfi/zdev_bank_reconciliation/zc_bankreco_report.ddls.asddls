//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Bank Reco Accounting Doc Details'
//@Metadata.ignorePropagatedAnnotations: true
//@Metadata.allowExtensions: true
//@UI.headerInfo: {
//    typeName: 'Bank Reconciliation',
//    typeNamePlural: 'Bank Reconciliation Details'
//}
//
//define view entity ZC_BANKRECO_REPORT
//    as select from ZI_BANKRECO_REPORT as Report
//{
//    @UI.selectionField: [{ position: 10 }]
//    @EndUserText.label: 'Company Code'
//    key Report.CompanyCode,
//    key Report.AccountingDocument,
//    key Report.FiscalYear,
//    key Report.AccountingDocumentItem,
//
//       @UI.selectionField: [{ position: 40 }]
//       @EndUserText.label: 'Clearing Date'
//        Report.ClearingDate,
//        Report.DebitCreditCode,
//        Report.Supplier,
//        Report.Customer,
//        
//        @UI.selectionField: [{ position: 20 }]
//        @EndUserText.label: 'Posting Date'
//        Report.PostingDate,
//        Report.DocumentDate,
//        Report.HouseBank,
//        Report.HouseBankAccount,
//
//        @Semantics.amount.currencyCode: 'TransactionCurrency'
//        Report.AmountInTransactionCurrency,
//
//        Report.SupplierName,
//        Report.CustomerName,
//        Report.TransactionCurrency,
//        Report.AssignmentReference,
//        Report.BusinessPlace,
//        Report.AccountingDocumentType,
//        Report.GLAccount,
//        Report.GLAccountName,
//        Report.ChartOfAccounts,
//        Report.ClearingJournalEntry,
//        Report.ClearingJournalEntryFiscalYear,
//        Report.CostCenter,
//        Report.ControllingArea,
//
//        @Semantics.amount.currencyCode: 'BalanceTransactionCurrency'
//        Report.AmountInBalanceTransacCrcy,
//
//        Report.BalanceTransactionCurrency,
//        Report.ClearingCreationDate,
//        Report.ReverseDocument,
//        Report.ReverseDocumentFiscalYear,
//        Report.IsReversed,
//        Report.AccountingDocumentHeaderText,
//        Report.DocumentReferenceID,
//        Report.DocumentItemText,
//        Report.OutgoingCheque,
//        Report.ChequeVoidReason,
//        Report.VoidedChequeUsage,
//        Report.ChequeStatus,
//        Report.ClearingStatus
//}

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Reco Report - Consumption'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@ObjectModel.usageType: {
  serviceQuality: #X,
  sizeCategory: #XL,
  dataClass: #MIXED
}
@UI.headerInfo: {
  typeName: 'Bank Reconciliation',
  typeNamePlural: 'Bank Reconciliation'
}
define view entity ZC_BANKRECO_REPORT
  as select from ZI_BANKRECO_REPORT
{
      @UI.hidden: false
        @UI.selectionField: [{ position: 29 }]
  key CompanyCode,

      @UI.lineItem: [{ position: 20, label: 'Document Number' }]
      @UI.selectionField: [{ position: 30 }]
      @EndUserText.label: 'Document Number'
  key AccountingDocument,

      @UI.hidden: true
  key FiscalYear,

      @UI.hidden: true
  key AccountingDocumentItem,

      @UI.lineItem: [{ position: 10, label: 'Particulars' }]
      @EndUserText.label: 'Particulars'
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      Particulars,

      @UI.lineItem: [{ position: 15, label: 'House Bank' }]
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'House Bank'
      HouseBank,

      @UI.lineItem: [{ position: 30, label: 'Clearing Date' }]
      @UI.selectionField: [{ position: 40 }]
      @EndUserText.label: 'Clearing Date'
      ClearingDate,

      @UI.lineItem: [{ position: 40, label: 'Posting Date' }]
      @UI.selectionField: [{ position: 20 }]
      @EndUserText.label: 'Posting Date'
      PostingDate,

      @UI.lineItem: [{ position: 50, label: 'Assignment Reference' }]
      @UI.selectionField: [{ position: 50 }]
      @EndUserText.label: 'Assignment Reference'
      AssignmentReference,

      @UI.lineItem: [{ position: 60, label: 'D/C' }]
      @EndUserText.label: 'D/C'
      DebitCreditCode,

      @UI.hidden: true
      TransactionCurrency,

      @UI.lineItem: [{ position: 70, label: 'Payments' }]
      @EndUserText.label: 'Payments'
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Payments,

      @UI.lineItem: [{ position: 80, label: 'Receipts' }]
      @EndUserText.label: 'Receipts'
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Receipts,

      @UI.lineItem: [{ position: 90, label: 'Status' }]
      @UI.selectionField: [{ position: 60 }]
      @EndUserText.label: 'Status'
      ClearingStatus
}
