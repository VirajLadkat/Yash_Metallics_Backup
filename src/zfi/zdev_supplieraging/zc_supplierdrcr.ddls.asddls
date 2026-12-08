@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Debit Credit Report'
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: {
  typeName: 'Supplier Debit Credit',
  typeNamePlural: 'Supplier Debit Credit',
  title:       { type: #STANDARD, value: 'Supplier' },
  description: { type: #STANDARD, value: 'PartyName' }
}

define view entity ZC_SupplierDrCr
  as select from ZI_SupplierDrCr as Header
{
  @UI.selectionField: [{ position: 10 }]
  @UI.lineItem: [{ position: 10, label: 'Company Code' }]
  key Header.CompanyCode as CompanyCode,

  @UI.selectionField: [{ position: 20 }]
  @UI.lineItem: [{ position: 20, label: 'Supplier' }]
  key Header.Supplier as Supplier,

  key Header.Currency as Currency,

  @UI.lineItem: [{ position: 30, label: 'Supplier Name' }]
  Header.PartyName as PartyName,

  @UI.lineItem: [{ position: 40, label: 'Debit' }]
  @Semantics.amount.currencyCode: 'Currency'
  @Aggregation.default: #SUM
  Header.DebitAmount as DebitAmount,

  @UI.lineItem: [{ position: 50, label: 'Credit' }]
  @Semantics.amount.currencyCode: 'Currency'
  @Aggregation.default: #SUM
  Header.CreditAmount as CreditAmount
}
