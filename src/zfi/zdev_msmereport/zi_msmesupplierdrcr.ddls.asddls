//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier Debit Credit'
//@Metadata.ignorePropagatedAnnotations: true
//
//define view entity ZI_MSMESupplierDrCr
//  as select from I_APJrnlEntrItmAgingGrid(
//      P_KeyDate               : $session.system_date,
//      P_NetDueInterval1InDays : 30,
//      P_NetDueInterval2InDays : 60,
//      P_NetDueInterval3InDays : 90,
//      P_DisplayCurrency       : 'INR',
//      P_ExchangeRateType      : 'M'
//  ) as a
//
//  left outer join I_BuPaIdentification as _BuPaIdentification
//    on  _BuPaIdentification.BusinessPartner      = a.Supplier
//    and _BuPaIdentification.BPIdentificationType = 'MSME'
//
//  left outer join I_Supplier as _Supplier
//    on _Supplier.Supplier = a.Supplier
//{
//  key a.CompanyCode     as CompanyCode,
//  key a.ProfitCenter    as ProfitCenter,
//  key a.Supplier        as Supplier,
//  key a.DisplayCurrency as DisplayCurrency,
//
//      _Supplier.SupplierName                      as SupplierName,
//      _Supplier.FaxNumber                         as FaxNumber,
//      _BuPaIdentification.BPIdentificationType   as IdentificationType,
//      _BuPaIdentification.BPIdentificationNumber as IDNumber,
//
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( case when a.TotalAmountInDisplayCrcy > 0
//                then a.TotalAmountInDisplayCrcy
//                else cast( 0 as abap.curr(23,2) ) end )   as DebitAmount,
//
//      @Semantics.amount.currencyCode: 'DisplayCurrency'
//      sum( case when a.TotalAmountInDisplayCrcy < 0
//                then a.TotalAmountInDisplayCrcy * -1
//                else cast( 0 as abap.curr(23,2) ) end )   as CreditAmount
//}
//group by
//  a.CompanyCode,
//  a.ProfitCenter,
//  a.Supplier,
//  a.DisplayCurrency,
//  _Supplier.SupplierName,
//  _Supplier.FaxNumber,
//  _BuPaIdentification.BPIdentificationType,
//  _BuPaIdentification.BPIdentificationNumber

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MSME Supplier Debit Credit'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_MSMESupplierDrCr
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

  left outer join I_Supplier as _Supplier
    on _Supplier.Supplier = a.Supplier
{
  key a.CompanyCode     as CompanyCode,
  key a.ProfitCenter    as ProfitCenter,
  key a.Supplier        as Supplier,
  key a.DisplayCurrency as DisplayCurrency,
//  a._JournalEntry.PostingDate  as PostingDate,

      _Supplier.SupplierName                     as SupplierName,
      _Supplier.FaxNumber                        as FaxNumber,
      _BuPaIdentification.BPIdentificationType   as IdentificationType,
      _BuPaIdentification.BPIdentificationNumber as IDNumber,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( case when a.TotalAmountInDisplayCrcy > 0
                then a.TotalAmountInDisplayCrcy
                else cast( 0 as abap.curr(23,2) ) end )   as DebitAmount,

      @Semantics.amount.currencyCode: 'DisplayCurrency'
      sum( case when a.TotalAmountInDisplayCrcy < 0
                then a.TotalAmountInDisplayCrcy * -1
                else cast( 0 as abap.curr(23,2) ) end )   as CreditAmount
}
group by
  a.CompanyCode,
  a.ProfitCenter,
  a.Supplier,
  a.DisplayCurrency,
//  a._JournalEntry.PostingDate,
  _Supplier.SupplierName,
  _Supplier.FaxNumber,
  _BuPaIdentification.BPIdentificationType,
  _BuPaIdentification.BPIdentificationNumber
