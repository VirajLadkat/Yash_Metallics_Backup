@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MM Portal 01 CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_MM_PORTAL_01 as select from I_PurchaseOrderItemAPI01 as base
       left outer join I_Plant as plant on base.Plant = plant.Plant
{
    key base.PurchaseOrder,
    key base.PurchaseOrderItem,
    base.PurchasingDocumentDeletionCode,
    base.Material,
    base.PurchaseOrderItemText,
    base.Plant,
    base.PurchaseOrderQuantityUnit,
    @Semantics.amount.currencyCode: 'DocumentCurrency'
    base.NetAmount,
    @Semantics.amount.currencyCode: 'DocumentCurrency'
    base.GrossAmount,
    @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
    base.OrderQuantity,
    @Semantics.amount.currencyCode: 'DocumentCurrency'
    base.NetPriceAmount,
    base.TaxCode,
    base.BR_NCM,
    base.AccountAssignmentCategory,
    base.PurchaseOrderItemCategory, 
    //base.YY1_AdditionalDescrip2_PDI,
    base._PurchaseOrder.PurchaseOrderType,
    base._PurchaseOrder.ReleaseIsNotCompleted,
    base._PurchaseOrder.PurgReleaseSequenceStatus,
    base._PurchaseOrder.Supplier,
    base._PurchaseOrder.SupplyingPlant,
    base._PurchaseOrder.DocumentCurrency,
    base._PurchaseOrder.PurchaseOrderDate,
    base._PurchaseOrder.PurchasingCompletenessStatus,
    base._PurOrdScheduleLine.PurchaseOrderScheduleLine,
    base._PurOrdScheduleLine.ScheduleLineDeliveryDate,
    @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
    base._PurOrdScheduleLine.ScheduleLineOrderQuantity,
    @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
    base._PurOrdScheduleLine.RoughGoodsReceiptQty,
    base.MaterialGroup,
    base.IsCompletelyDelivered,
    base.InvoiceIsGoodsReceiptBased,
    base.GoodsReceiptIsExpected,
    base.Customer,
    base.OverdelivTolrtdLmtRatioInPct,
    base.UnderdelivTolrtdLmtRatioInPct,
    base.ProfitCenter,
    base.StockType,
    base._PurOrdAcctAssignment.CostCenter,
    base._PurOrdAcctAssignment.MasterFixedAsset,
    base._PurOrdAcctAssignment.ProjectNetwork,
    base._PurOrdAcctAssignment.GLAccount,
    base._PurOrdAcctAssignment.WBSElementInternalID_2,
    base.YY1_AdditionalDescrip1_PDI,
    base.YY1_YY1_ItemText_PDI as YY1_ItemText_PDI,
    plant.PlantName,
    plant._OrganizationAddress.CityName,
    plant._OrganizationAddress.DistrictName,
    plant._OrganizationAddress.StreetName,
    plant._OrganizationAddress.StreetPrefixName1,
    plant._OrganizationAddress.StreetPrefixName2,
    plant._OrganizationAddress.PostalCode
}
where base.IsCompletelyDelivered != 'X'
  and base.PurchasingDocumentDeletionCode != 'L'
