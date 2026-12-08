@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection view for Material Issue Slip'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_MATERIALISSUE
  as select from ZR_MaterialIssueSlip

{
  key MaterialDocument,
  key MaterialDocumentYear,
  key MaterialDocumentItem,

      Material,
      Plant,
      StorageLocation,
      Supplier,
      Customer,
      GoodsMovementType,
      DebitCreditCode,

      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      QuantityInBaseUnit,

      MaterialBaseUnit,

      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      QuantityInEntryUnit,

      EntryUnit,

      PostingDate,
      DocumentDate,

      ReversedMaterialDocumentYear,
      ReversedMaterialDocument,
      ReversedMaterialDocumentItem,

      GoodsRecipientName,
      CostCenter,
      GLAccount,
      ProductName,
      CreatedByUser,

      PostingDate_1,
      DocumentDate_1,
      BillOfLading,
      ReferenceDocument,
      Plant_1,
      StorageLocation_1,

      InventoryStockType,

      CompanyCodeCurrency,

      OrderID,
      OrderItem,
      GoodsMovementReasonCode,
      ProfitCenter,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      GdsMvtExtAmtInCoCodeCrcy,
      
      YY1_VehiclesNoVehNo_MMI,
//      MaterialDocumentHeaderText,
      YY1_GateEntryNumber_MMI,

      SupplierName,
      SupplierFullName,
      TaxNumber3,
      PhoneNumber1,
      BusinessPartnerPanNumber,

      AddressID,
      AddressPersonID,
      AddressRepresentationCode,

      StreetPrefixName1,
      StreetPrefixName2,
      StreetSuffixName1,
      StreetSuffixName2,

      StreetName,
      HouseNumber,
      Building,
      DistrictName,
      CityName,
      PostalCode,
      Region,
      Country
}
