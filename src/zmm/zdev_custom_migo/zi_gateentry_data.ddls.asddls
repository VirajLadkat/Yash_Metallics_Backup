@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Entry Data from MIGO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GATEENTRY_DATA
  as select from ZI_GATEENTRY_PENDING
{
  key GateEntryNumber,
  key Item,
  key ScheduleLine,
      PurchaseOrder,
      Plant,
      PlantName,
      DCNumber,
      SupplierName,
      TransporterName,
      SupplierInvoiceDate,
      SupplierInvoiceNumber,
      TransporterInvoiceNumber,
      EWayBillNumber,
      EWayBillDate,
      EInvoiceNumber,
      EInvoiceDate,
      VehicleNumber,
      ModeOfTransport,
      PONumber,
      Material,
      POType,
      Description,
      PODate,
      ComponentIssueNumber,
      GateNumber,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      POQuantity,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      ScheduledQuantity,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      InvoiceQuantity,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      BalanceQuantity,
      QuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      ReceivedQuantity,
      UnitPrice,
      total,
      MaterialGroup,
      PurchasingDocumentDeletionC_1,
      StorageLocation,
      PurchaseOrderItemCategory,
      ProfitCenter,
      AccountAssignmentCategory,
      StockType,
      BR_NCM,
      PurchaseOrderType,
      PurchasingDocumentDeletionCode,
      ReleaseIsNotCompleted,
      Supplier,
      CostCenter,
      MasterFixedAsset,
      ProjectNetwork,
      GLAccount,
      FixedAsset,
      ControllingArea,
      WBSElementInternalID_2,
      CostCenterDescription,
      TaxCode,
      BaseUnit,
      OrderPriceUnit,
      DocumentCurrency,
      PurchaseOrderQuantityUnit,
      Plant_1,
      YY1_ItemText_PDI,
      OutboundDeliveryItem,
      //      Tax_Rate,
      ConditionRateValue,
      MaterialDocument,
      MaterialDocumentItem,
      MatDocPO,
      MatDocPOItem,
      PostingStatus
}
where
      PostingStatus = 'X'
  and PurchaseOrder is not initial
