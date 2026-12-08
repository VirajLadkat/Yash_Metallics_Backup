@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Supplier Aging Report'
@Metadata.ignorePropagatedAnnotations: true
@Consumption.semanticObject: 'SupplierAging'
@UI.headerInfo: {
  typeName: 'Supplier Aging Report',
  typeNamePlural: 'Supplier Aging Report',
  title:       { type: #STANDARD, value: 'Supplier' },
  description: { type: #STANDARD, value: 'PartyName' }
}
define view entity ZC_SupplierAging
  with parameters AsOnDate : datum
  as select from ZI_SupplierAging( AsOnDate: $parameters.AsOnDate ) as Header

  association [0..*] to ZC_SupplierAgingDetail as _Details
    on  $projection.Supplier    = _Details.Supplier
    and $projection.CompanyCode = _Details.CompanyCode
{
      @UI.facet: [{
        id: 'Details',
        purpose: #STANDARD,
        type: #LINEITEM_REFERENCE,
        label: 'Line Items',
        position: 10,
        targetElement: '_Details'
      }]
      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 10, label: 'Supplier' }]
  key Header.Supplier    as Supplier,

      @UI.selectionField: [{ position: 11 }]
      @UI.lineItem: [{ position: 15, label: 'Company Code' }]
  key Header.CompanyCode as CompanyCode,

      @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
  key Header.PartyName   as PartyName,

      @UI.lineItem: [{ position: 30, label: 'No Due' }]
      @Aggregation.default: #SUM
      Header.Amt_NotDue as Amt_NotDue,

      @UI.lineItem: [{ position: 40, label: 'Amt 0-30 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_0_30 as Amt_0_30,

      @UI.lineItem: [{ position: 50, label: 'Amt 31-45 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_31_45 as Amt_31_45,

      @UI.lineItem: [{ position: 60, label: 'Amt 46-60 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_46_60 as Amt_46_60,

      @UI.lineItem: [{ position: 70, label: 'Amt 61-90 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_61_90 as Amt_61_90,

      @UI.lineItem: [{ position: 80, label: 'Amt 91-120 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_91_120 as Amt_91_120,

      @UI.lineItem: [{ position: 90, label: 'Amt 121-150 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_121_150 as Amt_121_150,

      @UI.lineItem: [{ position: 100, label: 'Amt 151-180 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_151_180 as Amt_151_180,

      @UI.lineItem: [{ position: 110, label: 'Amt 181-210 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_181_210 as Amt_181_210,

      @UI.lineItem: [{ position: 120, label: 'Amt Above 210 Days' }]
      @Aggregation.default: #SUM
      Header.Amt_210_Plus as Amt_210_Plus,

      @UI.lineItem: [{ position: 130, label: 'Total' }]
      @Aggregation.default: #SUM
      Header.TotalOutstanding as TotalOutstanding,

      _Details
}
