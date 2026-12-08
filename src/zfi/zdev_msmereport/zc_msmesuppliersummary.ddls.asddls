@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MSME Supplier Line Items'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZC_MSMESupplierSummary
  as select from ZI_MSMESupplierSummary as Item
{
      @UI.lineItem: [{ position: 10, label: 'Company Code' }]
  key Item.CompanyCode        as CompanyCode,

      @UI.lineItem: [{ position: 20, label: 'Fiscal Year' }]
  key Item.FiscalYear         as FiscalYear,

      @UI.lineItem: [{ position: 30, label: 'Journal Entry' }]
  key Item.JournalEntry       as JournalEntry,

      @UI.lineItem: [{ position: 40, label: 'Item' }]
  key Item.JournalEntryItem   as JournalEntryItem,
  
  
  @UI.lineItem: [{ position: 41, label: 'Journal Entry Date' }]
  key Item.PostingDate   as PostingDate,

  key Item.Supplier           as Supplier,
  
  key Item.ReconciliationAccount           as ReconciliationAccount,

      Item.DisplayCurrency    as DisplayCurrency,

      @UI.lineItem: [{ position: 50, label: 'Profit Center' }]
      Item.ProfitCenter       as ProfitCenter,

      Item.SupplierName       as SupplierName,

      @UI.lineItem: [{ position: 60, label: 'Total Amount' }]
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      Item.TotalAmount        as TotalAmount,

      @UI.lineItem: [{ position: 70, label: 'Overdue Amount' }]
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      Item.OverDueAmount      as OverDueAmount,

      @UI.lineItem: [{ position: 80, label: 'Amount 1st Due Period' }]
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      Item.Amount1stDuePeriod as Amount1stDuePeriod,

      @UI.lineItem: [{ position: 90, label: 'Amount 2nd Due Period' }]
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      Item.Amount2ndDuePeriod as Amount2ndDuePeriod,

      @UI.lineItem: [{ position: 100, label: 'Amount 3rd Due Period' }]
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      Item.Amount3rdDuePeriod as Amount3rdDuePeriod,

      @UI.lineItem: [{ position: 110, label: 'Amount 4th Due Period' }]
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      Item.Amount4thDuePeriod as Amount4thDuePeriod
}
