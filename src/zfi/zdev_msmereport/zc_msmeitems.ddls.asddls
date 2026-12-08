//
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier List'
//@Metadata.ignorePropagatedAnnotations: true
//
//@UI.headerInfo: {
//  typeName: 'MSME Supplier',
//  typeNamePlural: 'MSME Suppliers',
//  title:       { type: #STANDARD, value: 'SupplierName' },
//  description: { type: #STANDARD, value: 'Supplier' }
//}
//
//define view entity ZC_MSMEItems
//  as select from ZI_MSMEItems as Header
//
//  association [0..*] to ZC_MSMESupplierSummary as _Details
//    on  $projection.Supplier     = _Details.Supplier
//    and $projection.CurrencyCode = _Details.DisplayCurrency
//{
//      
//      @UI.selectionField: [{ position: 10 }]
//      @UI.lineItem: [{ position: 10, label: 'Company Code' }]
//      key Header.CompanyCode           as CompanyCode,
//      
//      @UI.selectionField: [{ position: 11 }]
//      @UI.lineItem: [{ position: 11, label: 'Profit Center' }]
//      key Header.ProfitCenter           as ProfitCenter,
//      
//      
//      @UI.selectionField: [{ position: 12 }]
//      @UI.lineItem: [{ position: 12, label: 'Supplier' }]
//      key Header.Supplier           as Supplier,
//
//      key Header.DisplayCurrency    as CurrencyCode,
//      
//      
//      @UI.selectionField: [{ position: 13 }]
//      @UI.lineItem: [{ position: 13, label: 'Reconciliation Account' }]
//      Header.ReconciliationAccount as ReconciliationAccount,
//
//      @UI.selectionField: [{ position: 20 }]
//      @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
//      Header.SupplierName       as SupplierName,
//
//      @UI.lineItem: [{ position: 30, label: 'Total Amount' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.TotalAmount        as TotalAmount,
//
//      @UI.lineItem: [{ position: 40, label: 'Overdue Amount' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.OverDueAmount      as OverDueAmount,
//
//      @UI.lineItem: [{ position: 50, label: '0-30' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.Amount1stDuePeriod as Amount1stDuePeriod,
//
//      @UI.lineItem: [{ position: 60, label: '31-60' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.Amount2ndDuePeriod as Amount2ndDuePeriod,
//
//      @UI.lineItem: [{ position: 70, label: '61-90' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.Amount3rdDuePeriod as Amount3rdDuePeriod,
//
//      @UI.lineItem: [{ position: 80, label: 'Amount 4th Due Period' }]
//      @Semantics.amount.currencyCode: 'CurrencyCode'
//      Header.Amount4thDuePeriod as Amount4thDuePeriod,
//
//      @UI.lineItem: [{ position: 81, label: 'Fax Number' }]
//      Header.FaxNumber          as FaxNumber,
//
//      @UI.lineItem: [{ position: 82, label: 'Identification Type' }]
//      Header.IdentificationType as IdentificationType,
//
//      @UI.lineItem: [{ position: 83, label: 'ID Number' }]
//      Header.IDNumber           as IDNumber,
//
//      @UI.facet: [{
//        id: 'Details',
//        purpose: #STANDARD,
//        type: #LINEITEM_REFERENCE,
//        label: 'MSME Aging Details',
//        position: 10,
//        targetElement: '_Details'
//      }]
//      _Details
//}



//
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier List'
//@Metadata.ignorePropagatedAnnotations: true
//
//@UI.headerInfo: {
//    typeName: 'MSME Supplier',
//    typeNamePlural: 'MSME Suppliers',
//    title:       { type: #STANDARD, value: 'SupplierName' },
//    description: { type: #STANDARD, value: 'Supplier' }
//}
//
//define view entity ZC_MSMEItems
//    as select from ZI_MSMEItems as Header
//
//
//    association [0..*] to ZC_MSMESupplierSummary as _Details
//        on  $projection.Supplier     = _Details.Supplier
//        and $projection.CompanyCode  = _Details.CompanyCode
//        and $projection.CurrencyCode = _Details.DisplayCurrency
//{
//    @UI.selectionField: [{ position: 10 }]
//    @UI.lineItem: [{ position: 10, label: 'Company Code' }]
//    key Header.CompanyCode as CompanyCode,
//
//    @UI.selectionField: [{ position: 12 }]
//    @UI.lineItem: [{ position: 12, label: 'Supplier' }]
//    key Header.Supplier as Supplier,
//
//    key Header.DisplayCurrency as CurrencyCode,
//    
//    
//    @UI.selectionField: [{ position: 13 }]
//    @UI.lineItem: [{ position: 13, label: 'Reconciliation Account' }]
//    Header.ReconciliationAccount as ReconciliationAccount,
//    
//    @UI.selectionField: [{ position: 20 }]
//    @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
//    Header.SupplierName as SupplierName,
//
//    @UI.lineItem: [{ position: 30, label: 'Total Amount' }]
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.TotalAmount as TotalAmount,
//
//    @UI.lineItem: [{ position: 40, label: 'Overdue Amount' }]
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.OverDueAmount as OverDueAmount,
//
//    @UI.lineItem: [{ position: 50, label: '0-30 Days' }]
//    @EndUserText.label: '0-30 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount1stDuePeriod as Amount1stDuePeriod,
//
//    @UI.lineItem: [{ position: 60, label: '31-60 Days' }]
//    @EndUserText.label: '31-60 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount2ndDuePeriod as Amount2ndDuePeriod,
//
//    @UI.lineItem: [{ position: 70, label: '61-90 Days' }]
//    @EndUserText.label: '61-90 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount3rdDuePeriod as Amount3rdDuePeriod,
//
//    @UI.lineItem: [{ position: 80, label: 'Above 90 Days' }]
//    @EndUserText.label: 'Above 90 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount4thDuePeriod as Amount4thDuePeriod,
//
//    @UI.lineItem: [{ position: 81, label: 'Fax Number' }]
//    Header.FaxNumber as FaxNumber,
//
//    @UI.lineItem: [{ position: 82, label: 'Identification Type' }]
//    Header.IdentificationType as IdentificationType,
//
//    @UI.lineItem: [{ position: 83, label: 'ID Number' }]
//    Header.IDNumber as IDNumber,
//
//    @UI.facet: [{
//        id: 'Details',
//        purpose: #STANDARD,
//        type: #LINEITEM_REFERENCE,
//        label: 'MSME Aging Details',
//        position: 10,
//        targetElement: '_Details'
//    }]
//
//    _Details
//}

//
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'MSME Supplier List'
//@Metadata.ignorePropagatedAnnotations: true
//
//@UI.headerInfo: {
//    typeName: 'MSME Supplier',
//    typeNamePlural: 'MSME Suppliers',
//    title:       { type: #STANDARD, value: 'SupplierName' },
//    description: { type: #STANDARD, value: 'Supplier' }
//}
//
//define view entity ZC_MSMEItems
//  with parameters
//    @EndUserText.label: 'Posting Date'
//    @Environment.systemField: #SYSTEM_DATE
//    P_KeyDate : abap.dats
//  as select from ZI_MSMEItems( P_KeyDate : $parameters.P_KeyDate ) as Header
//{
//    @UI.selectionField: [{ position: 10 }]
//    @UI.lineItem: [{ position: 10, label: 'Company Code' }]
//    key Header.CompanyCode as CompanyCode,
//
//    @UI.selectionField: [{ position: 12 }]
//    @UI.lineItem: [{ position: 12, label: 'Supplier' }]
//    key Header.Supplier as Supplier,
//
//    key Header.DisplayCurrency as CurrencyCode,
//
//    @UI.selectionField: [{ position: 13 }]
//    @UI.lineItem: [{ position: 13, label: 'Reconciliation Account' }]
//    Header.ReconciliationAccount as ReconciliationAccount,
//
//    @UI.selectionField: [{ position: 20 }]
//    @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
//    Header.SupplierName as SupplierName,
//
//    @UI.lineItem: [{ position: 30, label: 'Total Amount' }]
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.TotalAmount as TotalAmount,
//
//    @UI.lineItem: [{ position: 40, label: 'Overdue Amount' }]
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.OverDueAmount as OverDueAmount,
//
//    @UI.lineItem: [{ position: 50, label: '0-30 Days' }]
//    @EndUserText.label: '0-30 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount1stDuePeriod as Amount1stDuePeriod,
//
//    @UI.lineItem: [{ position: 60, label: '31-60 Days' }]
//    @EndUserText.label: '31-60 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount2ndDuePeriod as Amount2ndDuePeriod,
//
//    @UI.lineItem: [{ position: 70, label: '61-90 Days' }]
//    @EndUserText.label: '61-90 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount3rdDuePeriod as Amount3rdDuePeriod,
//
//    @UI.lineItem: [{ position: 80, label: 'Above 90 Days' }]
//    @EndUserText.label: 'Above 90 Days'
//    @Semantics.amount.currencyCode: 'CurrencyCode'
//    Header.Amount4thDuePeriod as Amount4thDuePeriod,
//
//    @UI.lineItem: [{ position: 81, label: 'Fax Number' }]
//    Header.FaxNumber as FaxNumber,
//
//    @UI.lineItem: [{ position: 82, label: 'Identification Type' }]
//    Header.IdentificationType as IdentificationType,
//
//    @UI.lineItem: [{ position: 83, label: 'ID Number' }]
//    Header.IDNumber as IDNumber
//}



@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MSME Supplier List'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

@UI.headerInfo: {
    typeName: 'MSME Supplier',
    typeNamePlural: 'MSME Suppliers',
    title:       { type: #STANDARD, value: 'SupplierName' },
    description: { type: #STANDARD, value: 'Supplier' }
}

define view entity ZC_MSMEItems
    as select from ZI_MSMEItems as Header

    association [0..*] to ZC_MSMESupplierSummary as _Details
        on  $projection.Supplier     = _Details.Supplier
        and $projection.CompanyCode  = _Details.CompanyCode
        and $projection.CurrencyCode = _Details.DisplayCurrency
{
    @UI.selectionField: [{ position: 10 }]
    @UI.lineItem: [{ position: 10, label: 'Company Code' }]
    key Header.CompanyCode as CompanyCode,

    @UI.selectionField: [{ position: 12 }]
    @UI.lineItem: [{ position: 12, label: 'Supplier' }]
    key Header.Supplier as Supplier,

    key Header.DisplayCurrency as CurrencyCode,

    
    @UI.selectionField: [{ position: 11 }]
      @UI.lineItem: [{ position: 11, label: 'Profit Center' }]
      key Header.ProfitCenter           as ProfitCenter,


    @UI.selectionField: [{ position: 12 }]
    @UI.lineItem: [{ position: 12, label: 'Posting Date' }]
    @Consumption.filter.selectionType: #INTERVAL
    key Header.PostingDate as PostingDate,
    
    @UI.selectionField: [{ position: 13 }]
    @UI.lineItem: [{ position: 13, label: 'Reconciliation Account' }]
    Header.ReconciliationAccount as ReconciliationAccount,

    @UI.selectionField: [{ position: 20 }]
    @UI.lineItem: [{ position: 20, label: 'Supplier Name' }]
    Header.SupplierName as SupplierName,

    @UI.lineItem: [{ position: 30, label: 'Total Amount' }]
    @Semantics.amount.currencyCode: 'CurrencyCode'
    Header.TotalAmount as TotalAmount,

    @UI.lineItem: [{ position: 40, label: 'Overdue Amount' }]
    @Semantics.amount.currencyCode: 'CurrencyCode'
    Header.OverDueAmount as OverDueAmount,

    @UI.lineItem: [{ position: 50, label: '0-30 Days' }]
    @EndUserText.label: '0-30 Days'
    @Semantics.amount.currencyCode: 'CurrencyCode'
    Header.Amount1stDuePeriod as Amount1stDuePeriod,

    @UI.lineItem: [{ position: 60, label: '31-60 Days' }]
    @EndUserText.label: '31-60 Days'
    @Semantics.amount.currencyCode: 'CurrencyCode'
    Header.Amount2ndDuePeriod as Amount2ndDuePeriod,

    @UI.lineItem: [{ position: 70, label: '61-90 Days' }]
    @EndUserText.label: '61-90 Days'
    @Semantics.amount.currencyCode: 'CurrencyCode'
    Header.Amount3rdDuePeriod as Amount3rdDuePeriod,

    @UI.lineItem: [{ position: 80, label: 'Above 90 Days' }]
    @EndUserText.label: 'Above 90 Days'
    @Semantics.amount.currencyCode: 'CurrencyCode'
    Header.Amount4thDuePeriod as Amount4thDuePeriod,

    @UI.lineItem: [{ position: 81, label: 'Fax Number' }]
    Header.FaxNumber as FaxNumber,

    @UI.lineItem: [{ position: 82, label: 'Identification Type' }]
    Header.IdentificationType as IdentificationType,

    @UI.lineItem: [{ position: 83, label: 'ID Number' }]
    Header.IDNumber as IDNumber,

    @UI.facet: [{
        id: 'Details',
        purpose: #STANDARD,
        type: #LINEITEM_REFERENCE,
        label: 'MSME Aging Details',
        position: 10,
        targetElement: '_Details'
    }]

    _Details
}


