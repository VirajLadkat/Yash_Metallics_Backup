//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Supplier Aging Document Details'
//@Metadata.ignorePropagatedAnnotations: false
//@Metadata.allowExtensions: true
//define view entity ZC_SupplierAgingDetail
//  as select from ZI_SupplierAgingDetail
//{
//  key CompanyCode,
//  key FiscalYear,
//  key AccountingDocument,
//  key Supplier,
//  key Plant,
//
//      SupplierName,
//      AccountingDocumentType,
//      DocumentDate,
//      PostingDate,
//      NetDueDate,
//      ClearingDate,
//      ClearingJournalEntry,
//      DebitCreditCode,
//      Amt
//}
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Aging Line Items'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@UI.headerInfo: {
  typeName: 'Document',
  typeNamePlural: 'Documents',
  title: { type: #STANDARD, value: 'AccountingDocument' }
}
define view entity ZC_SupplierAgingDetail
  as select from ZI_SupplierAgingDetail as Detail
{
      @UI.hidden: true
  key Detail.DocNo,

      @UI.lineItem: [{ position: 10, label: 'Company Code', importance: #HIGH }]
  key Detail.CompanyCode,

      @UI.lineItem: [{ position: 20, label: 'Fiscal Year', importance: #LOW }]
  key Detail.FiscalYear,

      @UI.lineItem: [{ position: 30, label: 'Journal Entry', importance: #HIGH }]
  key Detail.AccountingDocument,

      @UI.lineItem: [{ position: 40, label: 'Plant', importance: #MEDIUM }]
  key Detail.Plant,

      @UI.hidden: true
  key Detail.Supplier,

      @UI.lineItem: [{ position: 50, label: 'Document Type', importance: #LOW }]
      Detail.AccountingDocumentType,

      @UI.lineItem: [{ position: 60, label: 'Document Date', importance: #MEDIUM }]
      Detail.DocumentDate,

      @UI.lineItem: [{ position: 70, label: 'Posting Date', importance: #HIGH }]
      Detail.PostingDate,

      @UI.lineItem: [{ position: 80, label: 'Net Due Date', importance: #MEDIUM }]
      Detail.NetDueDate,

      @UI.lineItem: [{ position: 90, label: 'Debit/Credit', importance: #LOW }]
      Detail.DebitCreditCode,

      @UI.lineItem: [{ position: 100, label: 'Clearing Date', importance: #LOW }]
      Detail.ClearingDate,

      @UI.lineItem: [{ position: 110, label: 'Clearing Document', importance: #LOW }]
      Detail.ClearingJournalEntry,

      @UI.lineItem: [{ position: 120, label: 'Amount', importance: #HIGH }]
      @Aggregation.default: #SUM
      Detail.Amt,

      @UI.lineItem: [{ position: 130, label: 'No Due', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      Detail.Amt_NotDue,

      @UI.lineItem: [{ position: 140, label: 'Amt 0-30 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      Detail.Amt_0_30,

      @UI.lineItem: [{ position: 150, label: 'Amt 31-45 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      Detail.Amt_31_45,

      @UI.lineItem: [{ position: 160, label: 'Amt 46-60 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      Detail.Amt_46_60,

      @UI.lineItem: [{ position: 170, label: 'Amt 61-90 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      Detail.Amt_61_90,

      @UI.lineItem: [{ position: 180, label: 'Amt 91-120 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      Detail.Amt_91_120,

      @UI.lineItem: [{ position: 190, label: 'Amt 121-150 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      Detail.Amt_121_150,

      @UI.lineItem: [{ position: 200, label: 'Amt 151-180 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      Detail.Amt_151_180,

      @UI.lineItem: [{ position: 210, label: 'Amt 181-210 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      Detail.Amt_181_210,

      @UI.lineItem: [{ position: 220, label: 'Amt Above 210 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      Detail.Amt_210_Plus,

      @UI.hidden: true
      Detail.SupplierName
}
