@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Debit Credit'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_SupplierDrCr
  as select from I_APJrnlEntrItmAgingGrid(
    P_KeyDate               : $session.system_date,
    P_NetDueInterval1InDays : 30,
    P_NetDueInterval2InDays : 60,
    P_NetDueInterval3InDays : 90,
    P_DisplayCurrency       : 'INR',
    P_ExchangeRateType      : 'M'
  ) as Aging

  left outer join I_Supplier as Supplier
    on Supplier.Supplier = Aging.Supplier

{
  key Aging.CompanyCode     as CompanyCode,
  key Aging.Supplier        as Supplier,
  key Aging.DisplayCurrency as Currency,

      Supplier.SupplierName as PartyName,

      @Semantics.amount.currencyCode: 'Currency'
      sum(
        case
          when Aging.TotalAmountInDisplayCrcy > 0
          then Aging.TotalAmountInDisplayCrcy
          else cast( 0 as abap.curr(23,2) )
        end
      ) as DebitAmount,

      @Semantics.amount.currencyCode: 'Currency'
      sum(
        case
          when Aging.TotalAmountInDisplayCrcy < 0
          then Aging.TotalAmountInDisplayCrcy * -1
          else cast( 0 as abap.curr(23,2) )
        end
      ) as CreditAmount
}

where
  Aging.Supplier <> ''

group by
  Aging.CompanyCode,
  Aging.Supplier,
  Aging.DisplayCurrency,
  Supplier.SupplierName
