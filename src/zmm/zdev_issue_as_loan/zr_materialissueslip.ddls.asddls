@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Material issue Slip'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_MaterialIssueSlip
  as select from    ZR_MaterialIssueSlipBase1 as Base

  //  association [0..1] to I_SupplierAddress as _SupplierAddress on _SupplierAddress.Supplier = base.Supplier

    left outer join I_Supplier                as Supplier on Supplier.Supplier = Base.Supplier

    left outer join I_Address_2               as Address  on Address.AddressID = Supplier.AddressID

{

  key Base.MaterialDocument,
  key Base.MaterialDocumentYear,
  key Base.MaterialDocumentItem,


      Base.Material,
      Base.Plant,
      Base.StorageLocation,
      Base.Supplier,
      Base.Customer,
      Base.GoodsMovementType,
      Base.DebitCreditCode,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      Base.QuantityInBaseUnit,
       @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      Base.QuantityInEntryUnit,
      Base.MaterialBaseUnit,
      Base.EntryUnit,
      Base.PostingDate,
      Base.DocumentDate,
      Base.ReversedMaterialDocumentYear,
      Base.ReversedMaterialDocumentItem,
      Base.ReversedMaterialDocument,
      Base.GoodsRecipientName,
      Base.CostCenter,
      Base.GLAccount,
      Base.ProductName,
      Base.CreatedByUser,
      Base.PostingDate_1,
      Base.DocumentDate_1,
      Base.BillOfLading,
      Base.ReferenceDocument,
      Base.Plant_1,
      Base.StorageLocation_1,
      Base.InventoryStockType,
      Base.CompanyCodeCurrency,
      Base.OrderID,
      Base.OrderItem,
      Base.GoodsMovementReasonCode,
      Base.ProfitCenter,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      Base.GdsMvtExtAmtInCoCodeCrcy,
//      Base.MaterialDocumentHeaderText,
      Base.YY1_VehiclesNoVehNo_MMI,
      Base.YY1_GateEntryNumber_MMI,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      Base.InventoryPrice,

      Address.StreetPrefixName1,
      Address.StreetPrefixName2,
      Address.StreetSuffixName1,
      Address.StreetSuffixName2,
      Address.AddressID,
      Address.AddressPersonID,
      Address.AddressRepresentationCode,
//      Address.BPIdentificationNumber,
      Address.DistrictName,
      Address.Country   as Country_1,
      Supplier.SupplierName,
      Supplier.TaxNumber3,
      Supplier.SupplierFullName,
      Supplier.PhoneNumber1,
      Supplier.BusinessPartnerPanNumber,
      Address.AddressID as AddressID_1,

      Address.StreetName,
      Address.HouseNumber,
      Address.CityName,
      Address.PostalCode,
      Address.Region,
      Address.Country,
      Address.Building
}

where ( Base.GoodsMovementType = '941'
//     or Base.GoodsMovementType = '945'
     or Base.GoodsMovementType = '952'
     or Base.GoodsMovementType = '911'
     or Base.GoodsMovementType = '943' )
  and Base.DebitCreditCode = 'H'

