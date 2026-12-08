//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier Wise Totals'
//@Metadata.ignorePropagatedAnnotations: true
//
//define view entity ZI_MSMEItems
//  as select from I_APJrnlEntrItmAgingGrid(
//      P_KeyDate               : $session.system_date,
//      P_NetDueInterval1InDays : 30,
//      P_NetDueInterval2InDays : 60,
//      P_NetDueInterval3InDays : 90,
//      P_DisplayCurrency       : 'INR',
//      P_ExchangeRateType      : 'M'
//  ) as a
//
//  inner join I_BuPaIdentification as _BuPaIdentification
//    on  _BuPaIdentification.BusinessPartner = a.Supplier
//
//  left outer join I_Supplier as _Supplier
//    on _Supplier.Supplier = a.Supplier
//
//  association [0..*] to ZI_MSMESupplierSummary as _Details
//    on  $projection.Supplier        = _Details.Supplier
//    and $projection.CompanyCode     = _Details.CompanyCode
//    and $projection.DisplayCurrency = _Details.DisplayCurrency
//{
//  key a.CompanyCode,
//  key a.Supplier        as Supplier,
//  key a.DisplayCurrency as DisplayCurrency,
//  a.ReconciliationAccount,
//
//      _Supplier.SupplierName as SupplierName,
//
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.TotalAmountInDisplayCrcy ) as TotalAmount,
//
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.TotalOverdueAmtInDspCrcy ) as OverDueAmount,
//
//      @EndUserText.label: '0-30 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl1AmtInDspCrcy ) as Amount1stDuePeriod,
//
//      @EndUserText.label: '31-60 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl2AmtInDspCrcy ) as Amount2ndDuePeriod,
//
//      @EndUserText.label: '61-90 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl3AmtInDspCrcy ) as Amount3rdDuePeriod,
//
//      @EndUserText.label: 'Above 90 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl4AmtInDspCrcy ) as Amount4thDuePeriod,
//
//      _Supplier.FaxNumber                        as FaxNumber,
//      _BuPaIdentification.BPIdentificationType   as IdentificationType,
//      _BuPaIdentification.BPIdentificationNumber as IDNumber,
//
//      _Details
//}
//where _BuPaIdentification.BPIdentificationType = 'MSME'
//group by
//  a.CompanyCode,
//  a.Supplier,
//  a.DisplayCurrency,
//  a.ReconciliationAccount,
//  _Supplier.SupplierName,
//  _Supplier.FaxNumber,
//  _BuPaIdentification.BPIdentificationType,
//  _BuPaIdentification.BPIdentificationNumber
  
//
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier Wise Totals'
//@Metadata.ignorePropagatedAnnotations: true
//
//define view entity ZI_MSMEItems
//  as select from I_APJrnlEntrItmAgingGrid(
//      P_KeyDate               : $session.system_date,
//      P_NetDueInterval1InDays : 30,
//      P_NetDueInterval2InDays : 60,
//      P_NetDueInterval3InDays : 90,
//      P_DisplayCurrency       : 'INR',
//      P_ExchangeRateType      : 'M'
//  ) as a
//
//  inner join I_BuPaIdentification as _BuPaIdentification
//    on  _BuPaIdentification.BusinessPartner      = a.Supplier
//    
//
//  left outer join I_Supplier as _Supplier
//    on _Supplier.Supplier = a.Supplier
//
//  association [0..*] to ZI_MSMESupplierSummary as _Details
//    on  $projection.Supplier        = _Details.Supplier
//    and $projection.DisplayCurrency = _Details.DisplayCurrency
//{
//  key a.CompanyCode,
//  key a.ProfitCenter,
//  key a.Supplier        as Supplier,
//  key a.DisplayCurrency as DisplayCurrency,
//  key a._JournalEntry.PostingDate  as PostingDate,
////      a.GLAccount       as GLAccount,
//      _Supplier.SupplierName as SupplierName,
//
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.TotalAmountInDisplayCrcy ) as TotalAmount,
//
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.TotalOverdueAmtInDspCrcy ) as OverDueAmount,
//
//      @EndUserText.label: '0-30 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl1AmtInDspCrcy ) as Amount1stDuePeriod,
//
//      @EndUserText.label: '31-60 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl2AmtInDspCrcy ) as Amount2ndDuePeriod,
//
//
//      @EndUserText.label: '61-90 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl3AmtInDspCrcy ) as Amount3rdDuePeriod,
//
//      @EndUserText.label: '91-120 Days'
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( a.NetDueIntvl4AmtInDspCrcy ) as Amount4thDuePeriod,
//
//      _Supplier.FaxNumber                        as FaxNumber,
//      _BuPaIdentification.BPIdentificationType   as IdentificationType,
//      _BuPaIdentification.BPIdentificationNumber as IDNumber,
//
//      _Details
//}
//where _BuPaIdentification.BPIdentificationType = 'MSME'
//group by
// a.CompanyCode,
// a.ProfitCenter,
// a._JournalEntry.PostingDate,
//  a.Supplier,
//  a.DisplayCurrency,
//  a.GLAccount,
//  _Supplier.SupplierName,
//  _Supplier.FaxNumber,
//  _BuPaIdentification.BPIdentificationType,
//  _BuPaIdentification.BPIdentificationNumber
//
//





@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MSME Supplier Wise Totals'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_MSMEItems
  as select from I_APJrnlEntrItmAgingGrid(
   
      P_KeyDate               : $session.system_date,
      P_NetDueInterval1InDays : 30,
      P_NetDueInterval2InDays : 60,
      P_NetDueInterval3InDays : 90,
      P_DisplayCurrency       : 'INR',
      P_ExchangeRateType      : 'M'
  ) as a

  inner join I_BuPaIdentification as _BuPaIdentification
    on  _BuPaIdentification.BusinessPartner = a.Supplier

  left outer join I_Supplier as _Supplier
    on _Supplier.Supplier = a.Supplier

  association [0..*] to ZI_MSMESupplierSummary as _Details
    on  $projection.Supplier        = _Details.Supplier
    and $projection.CompanyCode     = _Details.CompanyCode
    and $projection.DisplayCurrency = _Details.DisplayCurrency

    
{
  key a.CompanyCode,
  key a.Supplier        as Supplier,
  key a.DisplayCurrency as DisplayCurrency,
  @Consumption.filter.selectionType: #INTERVAL
  key a._JournalEntry.PostingDate  as PostingDate,
  a.ProfitCenter,
    a.ReconciliationAccount,
    
      _Supplier.SupplierName as SupplierName,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( a.TotalAmountInDisplayCrcy ) as TotalAmount,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( a.TotalOverdueAmtInDspCrcy ) as OverDueAmount,

      @EndUserText.label: '0-30 Days'
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( a.NetDueIntvl1AmtInDspCrcy ) as Amount1stDuePeriod,

      @EndUserText.label: '31-60 Days'
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( a.NetDueIntvl2AmtInDspCrcy ) as Amount2ndDuePeriod,

      @EndUserText.label: '61-90 Days'
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( a.NetDueIntvl3AmtInDspCrcy ) as Amount3rdDuePeriod,

      @EndUserText.label: 'Above 90 Days'
      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( a.NetDueIntvl4AmtInDspCrcy ) as Amount4thDuePeriod,

      _Supplier.FaxNumber                        as FaxNumber,
      _BuPaIdentification.BPIdentificationType   as IdentificationType,
      _BuPaIdentification.BPIdentificationNumber as IDNumber,

      _Details
}
where _BuPaIdentification.BPIdentificationType = 'MSME'
group by
  a.CompanyCode,
  a.Supplier,
  a.ProfitCenter,
  a.DisplayCurrency,
  a._JournalEntry.PostingDate,
  a.ReconciliationAccount,
  _Supplier.SupplierName,
  _Supplier.FaxNumber,
  _BuPaIdentification.BPIdentificationType,
  _BuPaIdentification.BPIdentificationNumber



