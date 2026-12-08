//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Supplier Aging Summary'
//@Metadata.ignorePropagatedAnnotations: true
//@Metadata.allowExtensions: true
//
//define view entity ZI_SupplierAgingSummary
//  as select from ZI_AgingCalculation(
//    AsOnDate: $session.system_date
//  )
//
//  association [0..*] to ZI_SupplierAgingDetail as _Details
//    on  $projection.Supplier    = _Details.Supplier
//    and $projection.CompanyCode = _Details.CompanyCode
//    and $projection.Plant       = _Details.Plant
//
//{
//  @EndUserText.label: 'Supplier'
//  @UI.lineItem: [{ position: 10, label: 'Supplier' }]
//  @UI.identification: [{ position: 10, label: 'Supplier' }]
//  key Supplier,
//
//  @EndUserText.label: 'Company Code'
//  @UI.lineItem: [{ position: 15, label: 'Company Code' }]
//  key CompanyCode,
//
//  @EndUserText.label: 'Plant'
//  @UI.lineItem: [{ position: 16, label: 'Plant' }]
//  key Plant,
//
//  @EndUserText.label: 'Supplier Name'
//  @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
//  @UI.identification: [{ position: 20, label: 'Supplier Name' }]
//  PartyName as SupplierName,
//
//  @EndUserText.label: 'Total Outstanding'
//  @UI.lineItem: [{ position: 30, label: 'Total Outstanding' }]
//  @UI.identification: [{ position: 30, label: 'Total Outstanding' }]
//  (
//      sum( Amt_NotDue )
//    + sum( Amt_0_30 )
//    + sum( Amt_31_60 )
//    + sum( Amt_61_90 )
//    + sum( Amt_91_120 )
//    + sum( Amt_121_150 )
//    + sum( Amt_151_180 )
//    + sum( Amt_181_210 )
//    + sum( Amt_210_Plus )
//  ) as TotalOutstanding,
//
//  @EndUserText.label: 'Not Due'
//  @UI.lineItem: [{ position: 40, label: 'Not Due' }]
//  sum( Amt_NotDue ) as Amt_NotDue,
//
//  @EndUserText.label: '0-30 Days'
//  @UI.lineItem: [{ position: 50, label: '0-30 Days' }]
//  sum( Amt_0_30 ) as Amt_0_30,
//
//  @EndUserText.label: '31-60 Days'
//  @UI.lineItem: [{ position: 60, label: '31-60 Days' }]
//  sum( Amt_31_60 ) as Amt_31_60,
//
//  @EndUserText.label: '61-90 Days'
//  @UI.lineItem: [{ position: 70, label: '61-90 Days' }]
//  sum( Amt_61_90 ) as Amt_61_90,
//
//  @EndUserText.label: '91-120 Days'
//  @UI.lineItem: [{ position: 80, label: '91-120 Days' }]
//  sum( Amt_91_120 ) as Amt_91_120,
//
//  @EndUserText.label: '121-150 Days'
//  @UI.lineItem: [{ position: 90, label: '121-150 Days' }]
//  sum( Amt_121_150 ) as Amt_121_150,
//
//  @EndUserText.label: '151-180 Days'
//  @UI.lineItem: [{ position: 100, label: '151-180 Days' }]
//  sum( Amt_151_180 ) as Amt_151_180,
//
//  @EndUserText.label: '181-210 Days'
//  @UI.lineItem: [{ position: 110, label: '181-210 Days' }]
//  sum( Amt_181_210 ) as Amt_181_210,
//
//  @EndUserText.label: 'Above 210 Days'
//  @UI.lineItem: [{ position: 120, label: 'Above 210 Days' }]
//  sum( Amt_210_Plus ) as Amt_210_Plus,
//
//  _Details
//}
//group by
//  Supplier,
//  CompanyCode,
//  Plant,
//  PartyName
//


@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Aging Summary'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define view entity ZI_SupplierAgingSummary
    as select from ZI_AgingCalculation(
        AsOnDate: $session.system_date
    )

    association [0..*] to ZI_SupplierAgingDetail as _Details
        on $projection.Supplier = _Details.Supplier

{
    @EndUserText.label: 'Supplier'
    @UI.lineItem: [{ position: 10, label: 'Supplier' }]
    @UI.identification: [{ position: 10, label: 'Supplier' }]
    @UI.selectionField: [{ position: 10 }]
    key Supplier,

    @EndUserText.label: 'Supplier Name'
    @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
    @UI.identification: [{ position: 20, label: 'Supplier Name' }]
    PartyName as SupplierName,

    @EndUserText.label: 'Total Outstanding'
    @UI.lineItem: [{ position: 30, label: 'Total Outstanding' }]
    (
        sum( Amt_NotDue )
      + sum( Amt_0_30 )
      + sum( Amt_31_60 )
      + sum( Amt_61_90 )
      + sum( Amt_91_120 )
      + sum( Amt_121_150 )
      + sum( Amt_151_180 )
      + sum( Amt_181_210 )
      + sum( Amt_210_Plus )
    ) as TotalOutstanding,

    @EndUserText.label: 'No Due'
    @UI.lineItem: [{ position: 40, label: 'No Due' }]
    sum( Amt_NotDue ) as Amt_NotDue,

    @EndUserText.label: 'Amt 0-30 Days'
    @UI.lineItem: [{ position: 50, label: 'Amt 0-30 Days' }]
    sum( Amt_0_30 ) as Amt_0_30,

    @EndUserText.label: 'Amt 31-60 Days'
    @UI.lineItem: [{ position: 60, label: 'Amt 31-60 Days' }]
    sum( Amt_31_60 ) as Amt_31_60,

    @EndUserText.label: 'Amt 61-90 Days'
    @UI.lineItem: [{ position: 70, label: 'Amt 61-90 Days' }]
    sum( Amt_61_90 ) as Amt_61_90,

    @EndUserText.label: 'Amt 91-120 Days'
    @UI.lineItem: [{ position: 80, label: 'Amt 91-120 Days' }]
    sum( Amt_91_120 ) as Amt_91_120,

    @EndUserText.label: 'Amt 121-150 Days'
    @UI.lineItem: [{ position: 90, label: 'Amt 121-150 Days' }]
    sum( Amt_121_150 ) as Amt_121_150,

    @EndUserText.label: 'Amt 151-180 Days'
    @UI.lineItem: [{ position: 100, label: 'Amt 151-180 Days' }]
    sum( Amt_151_180 ) as Amt_151_180,

    @EndUserText.label: 'Amt 181-210 Days'
    @UI.lineItem: [{ position: 110, label: 'Amt 181-210 Days' }]
    sum( Amt_181_210 ) as Amt_181_210,

    @EndUserText.label: 'Amt Above 210 Days'
    @UI.lineItem: [{ position: 120, label: 'Amt Above 210 Days' }]
    sum( Amt_210_Plus ) as Amt_210_Plus,

    _Details
}
group by
    Supplier,
    PartyName
