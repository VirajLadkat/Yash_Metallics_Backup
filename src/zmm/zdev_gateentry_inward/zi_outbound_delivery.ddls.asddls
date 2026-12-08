@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Details With Tax'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OUTBOUND_DELIVERY
  as select from ZI_OUTBOUND_DLV as obd
  association [0..1] to zdt_gst_tax_rate as _tax on _tax.taxcode = obd.TaxCode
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
      obd.Plant,
      obd.PlantName,
      obd.StorageLocation,
      obd.Supplier,
      obd.SupplierName,
      obd.Material,
      obd.PurchaseOrderItemText,
      obd.OrderPriceUnit,
      obd.PurchaseOrderQuantityUnit,
      obd.OverdelivTolrtdLmtRatioInPct,
      obd.UnderdelivTolrtdLmtRatioInPct,
      obd.PurchaseOrderItemCategory,
      obd.OrderID,
      obd.AccountAssignmentCategory,
      obd.MaterialGroup,
      obd.ProfitCenter,
      obd.StockType,
      obd.BR_NCM,
      obd.IsCompletelyDelivered,
      obd.TaxCode,
      obd.PurchaseOrderType,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      obd.OrderQuantity,
      obd.PurchaseOrderDate,
      obd.BillingDocument,
      obd.BillingDocumentItem,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      obd.NetAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      obd.GrossAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      obd.TaxAmount,
      obd.BillingDocumentItemText,
      obd.TransactionCurrency,
      obd.CreationDate,
      _tax.cgst,
      _tax.sgst,
      _tax.igst
}
