//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Supplier Aging Document Details'
//@Metadata.ignorePropagatedAnnotations: true
//
//define view entity ZI_SupplierAgingDetail
//  as select from ZI_OpenItems(
//    AsOnDate: $session.system_date
//  )
//{
//  key CompanyCode,
//  key FiscalYear,
//  key AccountingDocument,
//
//  @EndUserText.label: 'Supplier'
//  @UI.lineItem: [{ position: 10 }]
//  Supplier,
//
//  @EndUserText.label: 'Supplier Name'
//  @UI.lineItem: [{ position: 20 }]
//  PartyName as SupplierName,
//
//  @EndUserText.label: 'Document Type'
//  @UI.lineItem: [{ position: 30 }]
//  AccountingDocumentType,
//
//  @EndUserText.label: 'Document Date'
//  @UI.lineItem: [{ position: 40 }]
//  DocumentDate,
//
//  @EndUserText.label: 'Posting Date'
//  @UI.lineItem: [{ position: 50 }]
//  PostingDate,
//
//  @EndUserText.label: 'Net Due Date'
//  @UI.lineItem: [{ position: 60 }]
//  NetDueDate,
//
//  @EndUserText.label: 'Clearing Date'
//  @UI.lineItem: [{ position: 70 }]
//  ClearingDate,
//
//  @EndUserText.label: 'Clearing Document'
//  @UI.lineItem: [{ position: 80 }]
//  ClearingJournalEntry,
//
//  @EndUserText.label: 'Debit/Credit'
//  @UI.lineItem: [{ position: 90 }]
//  DebitCreditCode,
//
//  @EndUserText.label: 'Company Code'
//  @UI.lineItem: [{ position: 100 }]
//  CompanyCode as DetailCompanyCode,
//
//  @EndUserText.label: 'Plant'
//  @UI.lineItem: [{ position: 110 }]
//  Plant,
//
//  @EndUserText.label: 'Amount'
//  @UI.lineItem: [{ position: 120 }]
//  Amt
//}
//where
//      DZRec = 1
//  and Open_On_Key_Date = $session.system_date


//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Supplier Aging Line Items'
//@Metadata.ignorePropagatedAnnotations: true
//@UI.headerInfo: {
//  typeName: 'Document',
//  typeNamePlural: 'Documents',
//  title: { type: #STANDARD, value: 'AccountingDocument' }
//}
//define view entity ZI_SupplierAgingDetail
//  as select from ZI_OpenItems( AsOnDate: $session.system_date )
//{
//      @UI.lineItem: [{ position: 10, label: 'Company Code' }]
//  key CompanyCode,
//
//      @UI.lineItem: [{ position: 20, label: 'Fiscal Year' }]
//  key FiscalYear,
//
//      @UI.lineItem: [{ position: 30, label: 'Journal Entry' }]
//  key AccountingDocument,
//
//      @UI.lineItem: [{ position: 40, label: 'Plant' }]
//  key Plant,
//
//  key Supplier,
//
//      @UI.lineItem: [{ position: 50, label: 'Document Type' }]
//      AccountingDocumentType,
//
//      @UI.lineItem: [{ position: 60, label: 'Document Date' }]
//      DocumentDate,
//
//      @UI.lineItem: [{ position: 70, label: 'Posting Date' }]
//      PostingDate,
//
//      @UI.lineItem: [{ position: 80, label: 'Net Due Date' }]
//      NetDueDate,
//
//      @UI.lineItem: [{ position: 90, label: 'Debit/Credit' }]
//      DebitCreditCode,
//
//      @UI.lineItem: [{ position: 100, label: 'Clearing Date' }]
//      ClearingDate,
//
//      @UI.lineItem: [{ position: 110, label: 'Clearing Document' }]
//      ClearingJournalEntry,
//
//      @UI.lineItem: [{ position: 120, label: 'Amount' }]
//      Amt,
//
//      PartyName as SupplierName
//}
//where
//      DZRec = 1
//  and Open_On_Key_Date = $session.system_date


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Aging Line Items'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: {
  typeName: 'Document',
  typeNamePlural: 'Documents',
  title: { type: #STANDARD, value: 'AccountingDocument' }
}
define view entity ZI_SupplierAgingDetail
  as select from ZI_OpenItems( AsOnDate: $session.system_date )
{
  key DocNo,

      @UI.lineItem: [{ position: 10, label: 'Company Code', importance: #HIGH }]
  key CompanyCode,

      @UI.lineItem: [{ position: 20, label: 'Fiscal Year', importance: #LOW }]
  key FiscalYear,

      @UI.lineItem: [{ position: 30, label: 'Journal Entry', importance: #HIGH }]
  key AccountingDocument,

      @UI.lineItem: [{ position: 40, label: 'Plant', importance: #MEDIUM }]
  key Plant,

  key Supplier,

      @UI.lineItem: [{ position: 50, label: 'Document Type', importance: #LOW }]
      AccountingDocumentType,

      @UI.lineItem: [{ position: 60, label: 'Document Date', importance: #MEDIUM }]
      DocumentDate,

      @UI.lineItem: [{ position: 70, label: 'Posting Date', importance: #HIGH }]
      PostingDate,

      @UI.lineItem: [{ position: 80, label: 'Net Due Date', importance: #MEDIUM }]
      NetDueDate,

      @UI.lineItem: [{ position: 90, label: 'Debit/Credit', importance: #LOW }]
      DebitCreditCode,

      @UI.lineItem: [{ position: 100, label: 'Clearing Date', importance: #LOW }]
      ClearingDate,

      @UI.lineItem: [{ position: 110, label: 'Clearing Document', importance: #LOW }]
      ClearingJournalEntry,

      @UI.lineItem: [{ position: 120, label: 'Amount', importance: #HIGH }]
      @Aggregation.default: #SUM
      Amt,

      @UI.lineItem: [{ position: 130, label: 'No Due', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) < 0
           then Amt else 0 end as Amt_NotDue,

      @UI.lineItem: [{ position: 140, label: 'Amt 0-30 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 0 and 30
           then Amt else 0 end as Amt_0_30,

      @UI.lineItem: [{ position: 150, label: 'Amt 31-45 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 31 and 45
           then Amt else 0 end as Amt_31_45,

      @UI.lineItem: [{ position: 160, label: 'Amt 46-60 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 46 and 60
           then Amt else 0 end as Amt_46_60,

      @UI.lineItem: [{ position: 170, label: 'Amt 61-90 Days', importance: #MEDIUM }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 61 and 90
           then Amt else 0 end as Amt_61_90,

      @UI.lineItem: [{ position: 180, label: 'Amt 91-120 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 91 and 120
           then Amt else 0 end as Amt_91_120,

      @UI.lineItem: [{ position: 190, label: 'Amt 121-150 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 121 and 150
           then Amt else 0 end as Amt_121_150,

      @UI.lineItem: [{ position: 200, label: 'Amt 151-180 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 151 and 180
           then Amt else 0 end as Amt_151_180,

      @UI.lineItem: [{ position: 210, label: 'Amt 181-210 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) between 181 and 210
           then Amt else 0 end as Amt_181_210,

      @UI.lineItem: [{ position: 220, label: 'Amt Above 210 Days', importance: #LOW }]
      @Aggregation.default: #SUM
      case when dats_days_between( PostingDate, $session.system_date ) > 210
           then Amt else 0 end as Amt_210_Plus,

      PartyName as SupplierName
}
where
      DZRec = 1
  and Open_On_Key_Date = $session.system_date
