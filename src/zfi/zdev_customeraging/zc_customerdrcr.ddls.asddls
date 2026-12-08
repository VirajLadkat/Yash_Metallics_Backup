@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Debit Credit Report'
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: {
  typeName: 'Customer Debit Credit',
  typeNamePlural: 'Customer Debit Credit',
  title:       { type: #STANDARD, value: 'Customer' },
  description: { type: #STANDARD, value: 'PartyName' }
}

define view entity ZC_CustomerDrCr
  as select from ZI_CustomerDrCr as Header
{
  @UI.selectionField: [{ position: 10 }]
  @UI.lineItem: [{ position: 10, label: 'Company Code' }]
  key Header.CompanyCode as CompanyCode,

  @UI.selectionField: [{ position: 20 }]
  @UI.lineItem: [{ position: 20, label: 'Customer' }]
  key Header.Customer as Customer,

  key Header.Currency as Currency,

  @UI.lineItem: [{ position: 30, label: 'Customer Name' }]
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
