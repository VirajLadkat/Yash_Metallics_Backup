@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MM Portal 03 CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_MM_PORTAL_03
  as select from ZI_MM_PORTAL_02
{
  key PurchaseOrder,
  key PurchaseOrderItem,
  key PurchaseOrderScheduleLine,
      PurchasingDocumentDeletionCode,
      Material,
      PurchaseOrderItemText,
      Plant,
      PurchaseOrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      GrossAmount,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      OrderQuantity,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetPriceAmount,
      TaxCode,
      BR_NCM,
      AccountAssignmentCategory,
      PurchaseOrderItemCategory,
      PurchaseOrderType,
      ReleaseIsNotCompleted,
      PurgReleaseSequenceStatus,
      Supplier,
      SupplyingPlant,
      DocumentCurrency,
      ScheduleLineDeliveryDate,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      ScheduleLineOrderQuantity,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      RoughGoodsReceiptQty,
      PlantName,
      PlantCity,
      PlantDistrictName,
      PlantStreetName,
      PlantStreetPrefixName1,
      PlantStreetPrefixName2,
      PostalCode,
      MaterialGroup,
      IsCompletelyDelivered,
      InvoiceIsGoodsReceiptBased,
      GoodsReceiptIsExpected,
      Customer,
      OverdelivTolrtdLmtRatioInPct,
      UnderdelivTolrtdLmtRatioInPct,
      ProfitCenter,
      StockType,
      CostCenter,
      MasterFixedAsset,
      ProjectNetwork,
      GLAccount,
      WBSElementInternalID_2,
      PurchaseOrderDate,
      SupplierName,
      SupplierCity,
      SupplierDistrictName,
      SupplierPostalCode,
      SupplierStreetName,
      SupplierStreetPrefixName1,
      SupplierStreetPrefixName2,
      igst,
      sgst,
      cgst,
      Scheduled_Open_Quantity,
      YY1_AdditionalDescrip1_PDI,
      YY1_ItemText_PDI
}
where
      PurchaseOrderItemCategory != '3'
  and Scheduled_Open_Quantity   != 0.00
  and ReleaseIsNotCompleted     is initial
