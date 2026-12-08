@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MSME Supplier Line Items'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_MSMESupplierSummary
  as select from I_APJrnlEntrItmAgingGrid(
      P_KeyDate               : $session.system_date,
      P_NetDueInterval1InDays : 30,
      P_NetDueInterval2InDays : 60,
      P_NetDueInterval3InDays : 90,
      P_DisplayCurrency       : 'INR',
      P_ExchangeRateType      : 'M'
  ) as a

  left outer join I_BuPaIdentification as _BuPaIdentification
    on  _BuPaIdentification.BusinessPartner      = a.Supplier
    and _BuPaIdentification.BPIdentificationType = 'MSME'
    
    left outer join I_JournalEntry as _JournalEntry
    on  _JournalEntry.CompanyCode        = a.CompanyCode
    and _JournalEntry.FiscalYear         = a.FiscalYear
    and _JournalEntry.AccountingDocument = a.AccountingDocument

  left outer join I_Supplier as _Supplier
    on _Supplier.Supplier = a.Supplier
{
  key a.CompanyCode        as CompanyCode,
  key a.FiscalYear         as FiscalYear,
  key a.AccountingDocument as JournalEntry,
  key a.LedgerGLLineItem   as JournalEntryItem,
  key a.Supplier           as Supplier,
  a.ReconciliationAccount,
  
  

      a.ProfitCenter       as ProfitCenter,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      a.TotalAmountInDisplayCrcy as TotalAmount,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      a.TotalOverdueAmtInDspCrcy as OverDueAmount,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      a.NetDueIntvl1AmtInDspCrcy as Amount1stDuePeriod,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      a.NetDueIntvl2AmtInDspCrcy as Amount2ndDuePeriod,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      a.NetDueIntvl3AmtInDspCrcy as Amount3rdDuePeriod,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      a.NetDueIntvl4AmtInDspCrcy as Amount4thDuePeriod,

      a.DisplayCurrency          as DisplayCurrency,
      _Supplier.SupplierName     as SupplierName,
      _Supplier.FaxNumber        as FaxNumber,

      _BuPaIdentification.BPIdentificationType   as IdentificationType,
      _BuPaIdentification.BPIdentificationNumber as IDNumber,
      _JournalEntry.PostingDate            as PostingDate,
      _JournalEntry.DocumentDate           as DocumentDate,
      _JournalEntry.DocumentReferenceID    as DocumentReferenceID,
      _JournalEntry.AccountingDocumentType as AccountingDocumentType
}


