@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'View Entity for DEBIT NOTE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DEBIT_NOTE
  provider contract transactional_query
  as projection on ZI_DEBIT_NOTE
  association [1..1] to ZI_DEBIT_NOTE as _BaseEntity on $projection.CompanyCode = _BaseEntity.CompanyCode and $projection.AccountingDocument = _BaseEntity.AccountingDocument and $projection.FiscalYear = _BaseEntity.FiscalYear and $projection.AccountingDocumentItem = _BaseEntity.AccountingDocumentItem
  and $projection.Plant = _BaseEntity.Plant
{
  @EndUserText: {
    label: 'Company Code', 
    quickInfo: 'Company Code'
  }
  key CompanyCode,
  @EndUserText: {
    label: 'Journal Entry', 
    quickInfo: 'Journal Entry'
  }
  key AccountingDocument,
  @EndUserText: {
    label: 'Fiscal Year', 
    quickInfo: 'Fiscal Year'
  }
  key FiscalYear,
  @EndUserText: {
    label: 'Posting View Item', 
    quickInfo: 'Journal Entry Posting View Item'
  }
  key AccountingDocumentItem,
  
  @EndUserText: {
    label: 'Plant', 
    quickInfo: 'Plant'
  }
  key Plant
//  
//   @EndUserText: {
//    label: 'CompnayName', 
//    quickInfo: 'CompnayName'
//  }
//  CompnayName
//  
//   @EndUserText: {
//    label: 'CompnayAddress', 
//    quickInfo: 'CompnayAddress'
//  }
//  CompnayAddress,
//  
//   @EndUserText: {
//    label: 'GSTINNo', 
//    quickInfo: 'GSTINNo'
//  }
//  GSTINNo,
//  
//   @EndUserText: {
//    label: 'CompanyEmail', 
//    quickInfo: 'CompanyEmail'
//  }
//  CompanyEmail,
//  
//  @EndUserText: {
//    label: 'CompnayLogo', 
//    quickInfo: 'CompnayLogo'
//  }
//  CompnayLogo,
//  
//  @EndUserText: {
//    label: 'Tax Code', 
//    quickInfo: 'Tax on Sales/Purchases Code'
//  }
//  TaxCode,
//  
//  @EndUserText: {
//    label: 'CGST', 
//    quickInfo: 'CGST'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
// CGST,
//  
//  
//  @EndUserText: {
//    label: 'SGST', 
//    quickInfo: 'SGST'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//  SGST,
//  
//  
//  @EndUserText: {
//    label: 'IGST', 
//    quickInfo: 'IGST'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//  IGST,
// 
//  @EndUserText: {
//    label: 'CGSTRATE', 
//    quickInfo: 'CGSTRATE'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
// cgstrate,
// 
// @EndUserText: {
//    label: 'SGSTRATE', 
//    quickInfo: 'SGSTRATE'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
// sgstrate,
// 
// @EndUserText: {
//    label: 'IGSTRATE', 
//    quickInfo: 'IGSTRATE'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
// Igstrate,
// 
// @EndUserText: {
//    label: 'Invoice_Amount', 
//    quickInfo: 'Invoice_Amount'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
// Invoice_Amount,
// 
//  @EndUserText: {
//    label: 'Taxable_Value', 
//    quickInfo: 'Taxable_Value'
//  }
//  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
// Taxable_Value,
// 
//  @EndUserText: {
//    label: 'Item Text', 
//    quickInfo: 'Item Text'
//  }
//  DocumentItemText,
//  
//  @EndUserText: {
//    label: 'G/L Account', 
//    quickInfo: 'G/L Account'
//  }
//  GLAccount,
//  
//  @EndUserText: {
//    label: 'Supplier', 
//    quickInfo: 'Supplier'
//  }
//  Supplier,
//  
//  @EndUserText: {
//    label: 'Invoice Reference', 
//    quickInfo: 'Invoice Reference'
//  }
//  InvoiceReference,
//  
//  @EndUserText: {
//    label: 'Product', 
//    quickInfo: 'Product'
//  }
//  Product,
//  
//  @EndUserText: {
//    label: 'Purchasing Document', 
//    quickInfo: 'Purchasing Document'
//  }
//  PurchasingDocument,
//  @EndUserText: {
//    label: 'Business Place', 
//    quickInfo: 'Business Place'
//  }
//  BusinessPlace,
//  @EndUserText: {
//    label: 'Original Reference Document', 
//    quickInfo: 'Original Reference Document'
//  }
//  OriginalReferenceDocument,
//  @EndUserText: {
//    label: 'Posting Date', 
//    quickInfo: 'Posting Date'
//  }
//  PostingDate,
//  @EndUserText: {
//    label: 'Journal Entry Date', 
//    quickInfo: 'Journal Entry Date'
//  }
//  DocumentDate,
//  @EndUserText: {
//    label: 'Journal Entry Type', 
//    quickInfo: 'Journal Entry Type'
//  }
//  AccountingDocumentType,
//  @EndUserText: {
//    label: 'Amount in Company Code Currency', 
//    quickInfo: 'Amount in Company Code Currency'
//  }
//  @Semantics: {
//    amount.currencyCode: 'CompanyCodeCurrency'
//  }
//  AmountInCompanyCodeCurrency,
//  @EndUserText: {
//    label: 'Quantity in Entry Unit', 
//    quickInfo: 'Quantity in Entry Unit'
//  }
//  @Semantics: {
//    quantity.unitOfMeasure: 'GoodsMovementEntryUnit'
//  }
//  QuantityInEntryUnit,
//  @EndUserText: {
//    label: 'Base Unit of Measure', 
//    quickInfo: 'Base Unit of Measure'
//  }
//  BaseUnit,
//  @EndUserText: {
//    label: 'HSN/SAC Code', 
//    quickInfo: 'HSN or SAC Code'
//  }
//  IN_HSNOrSACCode,
//  @EndUserText: {
//    label: 'Company Code Currency', 
//    quickInfo: 'Company Code Currency'
//  }
//  CompanyCodeCurrency,
//  @EndUserText: {
//    label: 'Unit of Entry', 
//    quickInfo: 'Unit of entry'
//  }
//  GoodsMovementEntryUnit,
//  @EndUserText: {
//    label: 'Chart of Accounts', 
//    quickInfo: 'Chart of Accounts'
//  }
//  ChartOfAccounts,
//  @EndUserText: {
//    label: 'Purchasing Document Price Unit', 
//    quickInfo: 'Purchasing Document Price Unit'
//  }
//  PurchasingDocumentPriceUnit,
//  @EndUserText: {
//    label: 'Transaction Key', 
//    quickInfo: 'Transaction Key'
//  }
//  TransactionTypeDetermination,
//  @EndUserText: {
//    label: 'Name of Supplier', 
//    quickInfo: 'Name of Supplier'
//  }
//  SupplierName,
//  @EndUserText: {
//    label: 'Supplier Name', 
//    quickInfo: 'Supplier Full Name'
//  }
//  SupplierFullName,
//  @EndUserText: {
//    label: 'Tax Number 3', 
//    quickInfo: 'Tax Number 3'
//  }
//  TaxNumber3,
//  @EndUserText: {
//    label: 'Region', 
//    quickInfo: 'Region (State, Province, County)'
//  }
//  Region,
//  @EndUserText: {
//    label: 'City', 
//    quickInfo: 'City'
//  }
//  CityName,
//  @EndUserText: {
//    label: 'Postal Code', 
//    quickInfo: 'Postal Code'
//  }
//  PostalCode,
//  @EndUserText: {
//    label: 'Street', 
//    quickInfo: 'Street and House Number'
//  }
//  StreetName,
//  @EndUserText: {
//    label: 'Telephone 1', 
//    quickInfo: 'First telephone number'
//  }
//  PhoneNumber1,
//  @EndUserText: {
//    label: 'PAN', 
//    quickInfo: 'Permanent Account Number'
//  }
//  BusinessPartnerPanNumber,
//  @EndUserText: {
//    label: 'Email Address', 
//    quickInfo: 'Email Address'
//  }
//  EmailAddress,
//  @EndUserText: {
//    label: 'Address', 
//    quickInfo: 'Address'
//  }
//  AddressID,
//  @EndUserText: {
//    label: 'Street 2', 
//    quickInfo: 'Street 2'
//  }
//  StreetPrefixName1,
//  @EndUserText: {
//    label: 'Street 3', 
//    quickInfo: 'Street 3'
//  }
//  StreetPrefixName2,
//  @EndUserText: {
//    label: 'Street 4', 
//    quickInfo: 'Street 4'
//  }
//  StreetSuffixName1,
//  @EndUserText: {
//    label: 'Street 5', 
//    quickInfo: 'Street 5'
//  }
//  StreetSuffixName2,
//  @EndUserText: {
//    label: 'District', 
//    quickInfo: 'District'
//  }
//  DistrictName,
//  @EndUserText: {
//    label: 'House Number', 
//    quickInfo: 'House Number'
//  }
//  HouseNumber,
//  @EndUserText: {
//    label: 'Building Code', 
//    quickInfo: 'Building (Number or Code)'
//  }
//  Building,
//  @EndUserText: {
//    label: 'Net Order Value', 
//    quickInfo: 'Net Order Value in PO Currency'
//  }
//  @Semantics: {
//    amount.currencyCode: 'DocumentCurrency'
//  }
//  NetAmount,
//  @EndUserText: {
//    label: 'Net Order Price', 
//    quickInfo: 'Net Price in Purchasing Document (in Document Currency)'
//  }
//  @Semantics: {
//    amount.currencyCode: 'DocumentCurrency'
//  }
//  NetPriceAmount,
//  @EndUserText: {
//    label: 'Currency', 
//    quickInfo: 'Currency Key'
//  }
//  DocumentCurrency,
//  @EndUserText: {
//    label: 'Control Code', 
//    quickInfo: 'Control code for consumption taxes in foreign trade'
//  }
//  ConsumptionTaxCtrlCode,
//  @EndUserText: {
//    label: 'Product Description', 
//    quickInfo: 'Product Description'
//  }
//  ProductDescription,
//  @EndUserText: {
//    label: 'Document Reference ID', 
//    quickInfo: 'Document Reference ID'
//  }
//  DocumentReferenceID,
//  @EndUserText: {
//    label: 'G/L Account Name', 
//    quickInfo: 'G/L Account Name'
//  }
//  GLAccountName,
//  _BaseEntity
}
