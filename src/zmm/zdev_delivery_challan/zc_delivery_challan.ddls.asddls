@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: 'View Entity for Delivery Challan'
}
define view entity ZC_DELIVERY_CHALLAN
  as select from ZDELIVERY_CHALLAN
  association [1..1] to ZDELIVERY_CHALLAN as _BaseEntity on  $projection.BillingDocument = _BaseEntity.BillingDocument
                                                         and $projection.ITEM            = _BaseEntity.ITEM
                                                         and $projection.CompanyCode   = _BaseEntity.CompanyCode
{
      @EndUserText: {
        label: 'Billing Document',
        quickInfo: 'Billing Document'
      }
  key BillingDocument,
  
      @EndUserText: {
        label: 'Item',
        quickInfo: 'Billing Item'
      }
  key ITEM,
  
      @EndUserText: {
        label: 'Company Code',
        quickInfo: 'Company Code'
      }
  key CompanyCode,

      @EndUserText: {
        label: 'Item Description',
        quickInfo: 'Short Text for Sales Order Item'
      }
      Item_Description,


      @EndUserText: {
       label: 'Company Name',
       quickInfo: 'Company Name'
      }
      CompanyName,

      @EndUserText: {
       label: 'Company Address',
       quickInfo: 'Company Address'
      }
      CompanyAddress,

      @EndUserText: {
       label: 'GSTINNo',
       quickInfo: 'GSTINNo'
      }
      GSTINNo,

      @EndUserText: {
       label: 'Company Email',
       quickInfo: 'Company Email'
      }
      CompanyEmail,

      @EndUserText: {
       label: 'Company Logo',
       quickInfo: 'Company Logo'
      }
      CompanyLogo,

      @EndUserText: {
        label: 'Created On',
        quickInfo: 'Record Creation Date'
      }
      Created_On,
      @EndUserText: {
        label: 'Created By',
        quickInfo: 'Name of Person Responsible for Creating the Object'
      }
      Created_By,
      
      @EndUserText: {
        label: 'Time',
        quickInfo: 'Creation Time'
      }
      Time,
      
      @EndUserText: {
        label: 'Product',
        quickInfo: 'Product'
      }
      Product,
      @EndUserText: {
        label: 'Plant',
        quickInfo: 'Plant'
      }
      Plant,
      @EndUserText: {
        label: 'Unit of Weight',
        quickInfo: 'Unit of Weight'
      }
      ItemWeightUnit,
      @EndUserText: {
        label: 'Net Weight',
        quickInfo: 'Net Weight'
      }
      @Semantics: {
        quantity.unitOfMeasure: 'ItemWeightUnit'
      }
      ItemNetWeight,
      @EndUserText: {
        label: 'Gross Weight',
        quickInfo: 'Gross Weight'
      }
      @Semantics: {
        quantity.unitOfMeasure: 'BillingQuantityUnit'
      }
      ItemGrossWeight,
      @EndUserText: {
        label: 'Document Currency',
        quickInfo: 'SD Document Currency'
      }
      TransactionCurrency,
      @EndUserText: {
        label: 'Net Value',
        quickInfo: 'Net Value of Billing item in Document Currency'
      }
      @Semantics: {
        amount.currencyCode: 'TransactionCurrency'
      }
      NetAmount,
      @EndUserText: {
        label: 'Tax Amount',
        quickInfo: 'Tax Amount in Document Currency'
      }
      @Semantics: {
        amount.currencyCode: 'TransactionCurrency'
      }
      TaxAmount,
      @EndUserText: {
        label: 'Tax Code',
        quickInfo: 'Tax on Sales/Purchases Code'
      }
      TaxCode,
      @EndUserText: {
        label: 'Sales Unit',
        quickInfo: 'Sales Unit'
      }
      BillingQuantityUnit,
      @EndUserText: {
        label: 'Invoiced Quantity',
        quickInfo: 'Actual Invoiced Quantity'
      }
      @Semantics: {
        quantity.unitOfMeasure: 'BillingQuantityUnit'
      }
      BillingQuantity,
      @EndUserText: {
        label: 'Profit Center',
        quickInfo: 'Profit Center'
      }
      ProfitCenter,
      @EndUserText: {
        label: 'Payer',
        quickInfo: 'Payer'
      }
      PayerParty,
      @EndUserText: {
        label: 'Billing Date',
        quickInfo: 'Billing Date'
      }
      BillingDate,
      @EndUserText: {
        label: 'Vehicle No.',
        quickInfo: 'Vehicle No.'
      }
      YY1_VechicleNo_BDH,
      @EndUserText: {
        label: 'Remark',
        quickInfo: 'Remark'
      }
      YY1_ModeofDispatch_BDH,
    @EndUserText: {
        label: 'Transport Mode',
        quickInfo: 'Transport Mode'
      }
      YY1_Remark_BDH,
      @EndUserText: {
        label: 'Billing Type',
        quickInfo: 'Billing Type'
      }
      BillingType,
      @EndUserText: {
        label: 'Name of Supplier',
        quickInfo: 'Name of Supplier'
      }
      SupplierName,
      @EndUserText: {
        label: 'Supplier Name',
        quickInfo: 'Supplier Full Name'
      }
      SupplierFullName,
      @EndUserText: {
        label: 'Tax Number 3',
        quickInfo: 'Tax Number 3'
      }
      TaxNumber3,
      @EndUserText: {
        label: 'Region',
        quickInfo: 'Region (State, Province, County)'
      }
      Region,
      
      @EndUserText:{ 
      label: 'RegionName',
      quickInfo: 'RegionName' }
      RegionName,
      
      @EndUserText: {
        label: 'Telephone 1',
        quickInfo: 'First telephone number'
      }
      PhoneNumber1,
      @EndUserText: {
        label: 'PAN',
        quickInfo: 'Permanent Account Number'
      }
      BusinessPartnerPanNumber,
      @EndUserText: {
        label: 'City',
        quickInfo: 'City'
      }
      CityName,
      @EndUserText: {
        label: 'Postal Code',
        quickInfo: 'City Postal Code'
      }
      PostalCode,
      @EndUserText: {
        label: 'Street',
        quickInfo: 'Street'
      }
      StreetName,
      @EndUserText: {
        label: 'Street 2',
        quickInfo: 'Street 2'
      }
      StreetPrefixName1,
      @EndUserText: {
        label: 'Street 3',
        quickInfo: 'Street 3'
      }
      StreetPrefixName2,
      @EndUserText: {
        label: 'Street 4',
        quickInfo: 'Street 4'
      }
      StreetSuffixName1,
      @EndUserText: {
        label: 'Street 5',
        quickInfo: 'Street 5'
      }
      StreetSuffixName2,
      @EndUserText: {
        label: 'Address Number',
        quickInfo: 'Address Number'
      }
      AddressID,
      @EndUserText: {
        label: 'Control Code',
        quickInfo: 'Control code for consumption taxes in foreign trade'
      }
      Control_Code,
      @EndUserText: {
        label: 'Product Description',
        quickInfo: 'Product Description'
      }
      
      SCEWayBillNo,
      @EndUserText: {
        label: 'Eway Bill No',
        quickInfo: 'Eway Bill No'
      }
      ProductDescription,
      _BaseEntity
}
