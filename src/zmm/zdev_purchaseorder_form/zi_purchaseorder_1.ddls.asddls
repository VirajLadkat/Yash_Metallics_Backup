@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Purchase Order'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_Purchaseorder_1
  as select from I_PurchaseOrderItemAPI01 as item

  association [0..1] to I_PurchaseOrderAPI01      as _head
    on _head.PurchaseOrder = item.PurchaseOrder

  association [0..1] to I_PurOrdScheduleLineAPI01 as _Delivery
    on  _Delivery.PurchaseOrder             = item.PurchaseOrder
    and _Delivery.PurchaseOrderItem         = item.PurchaseOrderItem
{
  key item.PurchaseOrder,
  key item.PurchaseOrderItem,
      item.PurchaseOrderCategory,
      item.PurchasingDocumentDeletionCode,
      item.Material,
      item._ProductText.ProductName,
      item.MaterialType,
      item.PurchaseOrderItemText,
      item.Plant,
      _head.CompanyCode,
      item.Subcontractor,
      item.SupplierIsSubcontractor,
      item.PurchaseOrderQuantityUnit,
      item.ManualDeliveryAddressID,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      item.NetPriceQuantity,
      item.RequisitionerName,
      item.DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      item.NetAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      item.GrossAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      item.NetPriceAmount,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      item.OrderQuantity,
      item.TaxCode,
      item.YY1_AdditionalDescrip1_PDI,
      item.YY1_MaterialWeight_PDI,

      _head.PurchaseOrder as PurchaseOrder_1,
      _head.PurchaseOrderType,
      _head.CreatedByUser,
      _head.CreationDate,
      _head.PurchaseOrderDate,
      _head.PurchasingOrganization,
      _head.Supplier,
      _head.PaymentTerms,
      _head.PricingProcedure,
      _head.PricingDocument,
      _head.ValidityStartDate,
      _head.ValidityEndDate,
//      _head.YY1_additionalterms_PDH,
      _head.YY1_DISPATCH_CBO_SrNo_PDH,
      _head.YY1_DISPATCH_CBO_Dis_PDH,
      _head.YY1_CreditDays_PDH,
      _head.YY1_POValidityDate_PDH,
      _head.YY1_AdditionalRemark_PDH,
      _head.YY1_PoTestCertificate_PDH,
      _head.YY1_ReferenceDocument_PDH,
      _head.YY1_ReferenceDate_PDH,
      _head.YY1_KindAttnd_PDH,
//      _head.YY1_FreightByVendor_PDH,
      _Delivery.ScheduleLineDeliveryDate,

      dats_days_between( _head.CreationDate,
                         _Delivery.ScheduleLineDeliveryDate ) as DeliveryPeriod
}
