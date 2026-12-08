@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OUTBOUND_DLV
  as select from I_OutboundDeliveryItem as obd
  association [0..1] to I_PurchaseOrderItemAPI01 as _poItem   on  _poItem.PurchaseOrder     = obd.PurchaseOrder
                                                              and _poItem.PurchaseOrderItem = obd.PurchaseOrderItem
  association [0..*] to I_BillingDocumentItem    as _blngItem on  _blngItem.ReferenceSDDocument     = obd.OutboundDelivery
                                                              and _blngItem.ReferenceSDDocumentItem = obd.OutboundDeliveryItem
{
  key obd.OutboundDelivery,
  key obd.OutboundDeliveryItem,
      obd.PurchaseOrder,
      obd.PurchaseOrderItem,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      obd.ActualDeliveryQuantity,
      obd.DeliveryQuantityUnit,
      obd.Batch,
      obd.DeliveryDocumentItemCategory,
      _poItem.Plant,
      _poItem._Plant.PlantName,
      _poItem.StorageLocation,
      _poItem._PurchaseOrder.Supplier,
      _poItem._PurchaseOrder._Supplier.SupplierName,
      _poItem.Material,
      _poItem.PurchaseOrderItemText,
      _poItem.OrderPriceUnit,
      _poItem.PurchaseOrderQuantityUnit,
      _poItem.OverdelivTolrtdLmtRatioInPct,
      _poItem.UnderdelivTolrtdLmtRatioInPct,
      _poItem.PurchaseOrderItemCategory,
      _poItem._PurOrdAcctAssignment.OrderID,
      _poItem.AccountAssignmentCategory,
      _poItem.MaterialGroup,
      _poItem.ProfitCenter,
      _poItem.StockType,
      _poItem.BR_NCM,
      _poItem.IsCompletelyDelivered,
      _poItem.TaxCode,
      _poItem._PurchaseOrder.PurchaseOrderType,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      _poItem.OrderQuantity,
      _poItem._PurchaseOrder.PurchaseOrderDate,
      _blngItem.BillingDocument,
      _blngItem.BillingDocumentItem,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _blngItem.NetAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _blngItem.GrossAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      _blngItem.TaxAmount,
      _blngItem.BillingDocumentItemText,
      _blngItem.TransactionCurrency,
      _blngItem._BillingDocument.CreationDate
}
where
  (
       obd.DeliveryDocumentItemCategory = 'JNLN'
    or obd.DeliveryDocumentItemCategory = 'NLN'
  )
