//
//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Customer Aging Line Items'
//@Metadata.ignorePropagatedAnnotations: true
//
//@UI.headerInfo: {
//  typeName: 'Document',
//  typeNamePlural: 'Documents',
//  title: { type: #STANDARD, value: 'AccountingDocument' }
//}
//
//define view entity ZI_CustomerAgingDetail
//  as select from ZI_OpenItems(
//    AsOnDate: $session.system_date
//  ) as Item
//{
//  @UI.lineItem: [{ position: 10, label: 'Document Number', importance: #HIGH }]
//  key Item.DocNo,
//
//  @UI.lineItem: [{ position: 20, label: 'Company Code', importance: #HIGH }]
//  key Item.CompanyCode,
//
//  @UI.lineItem: [{ position: 30, label: 'Fiscal Year', importance: #MEDIUM }]
//  key Item.FiscalYear,
//
//  @UI.lineItem: [{ position: 40, label: 'Journal Entry', importance: #HIGH }]
//  key Item.AccountingDocument,
//
//  @UI.lineItem: [{ position: 50, label: 'Plant', importance: #MEDIUM }]
//  key Item.Plant,
//
//  @UI.lineItem: [{ position: 60, label: 'Customer', importance: #HIGH }]
//  key Item.Customer,
//
//  @UI.lineItem: [{ position: 70, label: 'Customer Name', importance: #MEDIUM }]
//  Item.PartyName as CustomerName,
//
//  @UI.lineItem: [{ position: 80, label: 'Document Type', importance: #LOW }]
//  Item.AccountingDocumentType,
//
//  @UI.lineItem: [{ position: 90, label: 'Document Date', importance: #MEDIUM }]
//  Item.DocumentDate,
//
//  @UI.lineItem: [{ position: 100, label: 'Posting Date', importance: #HIGH }]
//  Item.PostingDate,
//
//  @UI.lineItem: [{ position: 110, label: 'Net Due Date', importance: #MEDIUM }]
//  Item.NetDueDate,
//
//  @UI.lineItem: [{ position: 120, label: 'Debit/Credit', importance: #LOW }]
//  Item.DebitCreditCode,
//
//  @UI.lineItem: [{ position: 130, label: 'Clearing Date', importance: #LOW }]
//  Item.ClearingDate,
//
//  @UI.lineItem: [{ position: 140, label: 'Clearing Document', importance: #LOW }]
//  Item.ClearingJournalEntry,
//
//  @UI.lineItem: [{ position: 150, label: 'Amount', importance: #HIGH }]
//  @Aggregation.default: #SUM
//  Item.Amt,
//
//  @UI.lineItem: [{ position: 160, label: 'No Due', importance: #MEDIUM }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) < 0
//    then Item.Amt
//    else 0
//  end as Amt_NotDue,
//
//  @UI.lineItem: [{ position: 170, label: 'Amt 0-30 Days', importance: #MEDIUM }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 0 and 30
//    then Item.Amt
//    else 0
//  end as Amt_0_30,
//
//  @UI.lineItem: [{ position: 180, label: 'Amt 31-45 Days', importance: #MEDIUM }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 31 and 45
//    then Item.Amt
//    else 0
//  end as Amt_31_45,
//
//  @UI.lineItem: [{ position: 190, label: 'Amt 46-60 Days', importance: #MEDIUM }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 46 and 60
//    then Item.Amt
//    else 0
//  end as Amt_46_60,
//
//  @UI.lineItem: [{ position: 200, label: 'Amt 61-90 Days', importance: #MEDIUM }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 61 and 90
//    then Item.Amt
//    else 0
//  end as Amt_61_90,
//
//  @UI.lineItem: [{ position: 210, label: 'Amt 91-120 Days', importance: #LOW }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 91 and 120
//    then Item.Amt
//    else 0
//  end as Amt_91_120,
//
//  @UI.lineItem: [{ position: 220, label: 'Amt 121-150 Days', importance: #LOW }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 121 and 150
//    then Item.Amt
//    else 0
//  end as Amt_121_150,
//
//  @UI.lineItem: [{ position: 230, label: 'Amt 151-180 Days', importance: #LOW }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 151 and 180
//    then Item.Amt
//    else 0
//  end as Amt_151_180,
//
//  @UI.lineItem: [{ position: 240, label: 'Amt 181-210 Days', importance: #LOW }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) between 181 and 210
//    then Item.Amt
//    else 0
//  end as Amt_181_210,
//
//  @UI.lineItem: [{ position: 250, label: 'Amt Above 210 Days', importance: #LOW }]
//  @Aggregation.default: #SUM
//  case
//    when dats_days_between(
//      Item.PostingDate,
//      $session.system_date
//    ) > 210
//    then Item.Amt
//    else 0
//  end as Amt_210_Plus
//}
//where
//      Item.DZRec = 1
//  and Item.Open_On_Key_Date = $session.system_date


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Aging Line Items'
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: {
    typeName: 'Document',
    typeNamePlural: 'Documents',
    title: { type: #STANDARD, value: 'AccountingDocument' }
}

define view entity ZI_CustomerAgingDetail
    as select from ZI_CustomerOpenItems(
        AsOnDate: $session.system_date
    ) as Item
{
    key Item.DocNo,

    @UI.lineItem: [{ position: 10, label: 'Company Code', importance: #HIGH }]
    key Item.CompanyCode,

    @UI.lineItem: [{ position: 20, label: 'Fiscal Year', importance: #HIGH }]
    key Item.FiscalYear,

    @UI.lineItem: [{ position: 30, label: 'Journal Entry', importance: #HIGH }]
    key Item.AccountingDocument,

    @UI.lineItem: [{ position: 40, label: 'Plant', importance: #HIGH }]
    key Item.Plant,

    @UI.lineItem: [{ position: 45, label: 'Customer', importance: #HIGH }]
    key Item.Customer,

    @UI.lineItem: [{ position: 47, label: 'Customer Name', importance: #HIGH }]
    Item.PartyName as CustomerName,

    @UI.lineItem: [{ position: 50, label: 'Document Type', importance: #HIGH }]
    Item.AccountingDocumentType,

    @UI.lineItem: [{ position: 60, label: 'Document Date', importance: #HIGH }]
    Item.DocumentDate,

    @UI.lineItem: [{ position: 70, label: 'Posting Date', importance: #HIGH }]
    Item.PostingDate,

    @UI.lineItem: [{ position: 75, label: 'Due Calc Base Date', importance: #HIGH }]
    Item.DueCalculationBaseDate,

    @UI.lineItem: [{ position: 80, label: 'Net Due Date', importance: #HIGH }]
    Item.NetDueDate,

    @UI.lineItem: [{ position: 90, label: 'Debit/Credit', importance: #HIGH }]
    Item.DebitCreditCode,

    @UI.lineItem: [{ position: 100, label: 'Clearing Date', importance: #HIGH }]
    Item.ClearingDate,

    @UI.lineItem: [{ position: 110, label: 'Clearing Document', importance: #HIGH }]
    Item.ClearingJournalEntry,

    @UI.lineItem: [{ position: 120, label: 'Amount', importance: #HIGH }]
    @Aggregation.default: #SUM
    Item.Amt,

    @UI.lineItem: [{ position: 130, label: 'No Due', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) < 0
         then Item.Amt else 0 end as Amt_NotDue,

    @UI.lineItem: [{ position: 140, label: 'Amt 0-30 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 0 and 30
         then Item.Amt else 0 end as Amt_0_30,

    @UI.lineItem: [{ position: 150, label: 'Amt 31-45 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 31 and 45
         then Item.Amt else 0 end as Amt_31_45,

    @UI.lineItem: [{ position: 160, label: 'Amt 46-60 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 46 and 60
         then Item.Amt else 0 end as Amt_46_60,

    @UI.lineItem: [{ position: 170, label: 'Amt 61-90 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 61 and 90
         then Item.Amt else 0 end as Amt_61_90,

    @UI.lineItem: [{ position: 180, label: 'Amt 91-120 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 91 and 120
         then Item.Amt else 0 end as Amt_91_120,

    @UI.lineItem: [{ position: 190, label: 'Amt 121-150 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 121 and 150
         then Item.Amt else 0 end as Amt_121_150,

    @UI.lineItem: [{ position: 200, label: 'Amt 151-180 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 151 and 180
         then Item.Amt else 0 end as Amt_151_180,

    @UI.lineItem: [{ position: 210, label: 'Amt 181-210 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) between 181 and 210
         then Item.Amt else 0 end as Amt_181_210,

    @UI.lineItem: [{ position: 220, label: 'Amt Above 210 Days', importance: #HIGH }]
    @Aggregation.default: #SUM
    case when dats_days_between( Item.DueCalculationBaseDate, $session.system_date ) > 210
         then Item.Amt else 0 end as Amt_210_Plus
}
where
    (
           Item.ClearingDate = '00000000'
        or Item.ClearingDate > $session.system_date
        or Item.PostingDate >= $session.system_date
    )
    and Item.DZRec = 1
    and Item.Open_On_Key_Date = $session.system_date
