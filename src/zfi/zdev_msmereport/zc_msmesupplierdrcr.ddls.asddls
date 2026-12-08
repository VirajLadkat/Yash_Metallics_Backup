//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier Debit Credit'
//@Metadata.ignorePropagatedAnnotations: true
//
//@UI.headerInfo: {
//  typeName: 'Supplier',
//  typeNamePlural: 'Suppliers',
//  title:       { type: #STANDARD, value: 'SupplierName' },
//  description: { type: #STANDARD, value: 'Supplier' }
//}
//
//define view entity ZC_MSMESupplierDrCr
//  as select from ZI_MSMESupplierDrCr as Header
//{
//      @UI.selectionField: [{ position: 10 }]
//      @UI.lineItem: [{ position: 10, label: 'Company Code' }]
//  key Header.CompanyCode     as CompanyCode,
//
//      @UI.selectionField: [{ position: 11 }]
//      @UI.lineItem: [{ position: 11, label: 'Profit Center' }]
//  key Header.ProfitCenter    as ProfitCenter,
//
//      @UI.selectionField: [{ position: 12 }]
//      @UI.lineItem: [{ position: 12, label: 'Supplier' }]
//  key Header.Supplier        as Supplier,
//
//  key Header.DisplayCurrency as CurrencyCode,
//
//      @UI.selectionField: [{ position: 20 }]
//      @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
//      Header.SupplierName    as SupplierName,
//
//      @UI.lineItem: [{ position: 30, label: 'Debit' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.DebitAmount     as DebitAmount,
//
//      @UI.lineItem: [{ position: 40, label: 'Credit' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.CreditAmount    as CreditAmount,
//
//      @UI.lineItem: [{ position: 50, label: 'Fax Number' }]
//      Header.FaxNumber       as FaxNumber,
//
//      @UI.lineItem: [{ position: 60, label: 'Identification Type' }]
//      Header.IdentificationType as IdentificationType,
//
//      @UI.lineItem: [{ position: 70, label: 'ID Number' }]
//      Header.IDNumber        as IDNumber
//}

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MSME Supplier Debit Credit'
@Metadata.ignorePropagatedAnnotations: true

@UI.headerInfo: {
  typeName: 'Supplier',
  typeNamePlural: 'Suppliers',
  title:       { type: #STANDARD, value: 'SupplierName' },
  description: { type: #STANDARD, value: 'Supplier' }
}

define view entity ZC_MSMESupplierDrCr
  as select from ZI_MSMESupplierDrCr as Header
{
      @UI.selectionField: [{ position: 10 }]
      @UI.lineItem: [{ position: 10, label: 'Company Code' }]
  key Header.CompanyCode        as CompanyCode,

      @UI.selectionField: [{ position: 11 }]
      @UI.lineItem: [{ position: 11, label: 'Profit Center' }]
  key Header.ProfitCenter       as ProfitCenter,

      @UI.selectionField: [{ position: 12 }]
      @UI.lineItem: [{ position: 12, label: 'Supplier' }]
  key Header.Supplier           as Supplier,

  key Header.DisplayCurrency    as CurrencyCode,

//      @UI.selectionField: [{ position: 13 }]
//      @UI.lineItem: [{ position: 13, label: 'PostingDate' }]
//      Header.PostingDate       as PostingDate,

      @UI.selectionField: [{ position: 20 }]
      @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
      Header.SupplierName       as SupplierName,

      @UI.lineItem: [{ position: 30, label: 'Debit' }]
      @Semantics.amount.currencyCode: 'CurrencyCode'
      Header.DebitAmount        as DebitAmount,

      @UI.lineItem: [{ position: 40, label: 'Credit' }]
      @Semantics.amount.currencyCode: 'CurrencyCode'
      Header.CreditAmount       as CreditAmount,

      @UI.lineItem: [{ position: 50, label: 'Fax Number' }]
      Header.FaxNumber          as FaxNumber,

      @UI.lineItem: [{ position: 60, label: 'Identification Type' }]
      Header.IdentificationType as IdentificationType,

      @UI.lineItem: [{ position: 70, label: 'ID Number' }]
      Header.IDNumber           as IDNumber
}
