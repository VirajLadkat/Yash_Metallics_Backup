@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'MM Portal 02 CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_MM_PORTAL_02 as select from ZI_MM_PORTAL_01 as base
                                        left outer join I_Supplier as supp on base.Supplier = supp.Supplier
                                        left outer join zdt_gst_tax_rate as gstrate on base.TaxCode = gstrate.taxcode
{           
    key base.PurchaseOrder,
    key base.PurchaseOrderItem,
    key base.PurchaseOrderScheduleLine,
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
    base.PurchaseOrderType,
    base.ReleaseIsNotCompleted,
    base.PurgReleaseSequenceStatus,
    base.Supplier,
    base.SupplyingPlant,
    base.DocumentCurrency,
//    base.PurchaseOrderScheduleLine,
    base.ScheduleLineDeliveryDate,
    @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
    base.ScheduleLineOrderQuantity,
    @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
    base.RoughGoodsReceiptQty,
    base.PlantName,
    base.CityName as PlantCity,
    base.DistrictName as PlantDistrictName,
    base.StreetName as PlantStreetName,
    base.StreetPrefixName1 as PlantStreetPrefixName1,
    base.StreetPrefixName2 as PlantStreetPrefixName2,
    base.PostalCode,
    base.MaterialGroup,
    base.IsCompletelyDelivered,
    base.InvoiceIsGoodsReceiptBased,
    base.GoodsReceiptIsExpected,
    base.Customer,
    base.OverdelivTolrtdLmtRatioInPct,
    base.UnderdelivTolrtdLmtRatioInPct,
    base.ProfitCenter,
    base.StockType,
    base.CostCenter,
    base.MasterFixedAsset,
    base.ProjectNetwork,
    base.GLAccount,
    base.WBSElementInternalID_2,
    base.PurchaseOrderDate,
    base.YY1_AdditionalDescrip1_PDI,
    base.YY1_ItemText_PDI,
    supp.SupplierName,
    supp._AddressDefaultRepresentation.CityName as SupplierCity,
    supp._AddressDefaultRepresentation.DistrictName as SupplierDistrictName,
    supp._AddressDefaultRepresentation.PostalCode as SupplierPostalCode,
    supp._AddressDefaultRepresentation.StreetName as SupplierStreetName,
    supp._AddressDefaultRepresentation.StreetPrefixName1 as SupplierStreetPrefixName1,
    supp._AddressDefaultRepresentation.StreetPrefixName2 as SupplierStreetPrefixName2,
    gstrate.igst,
    gstrate.sgst,
    gstrate.cgst,
    cast( base.ScheduleLineOrderQuantity as abap.fltp ) - cast( base.RoughGoodsReceiptQty as abap.fltp ) as Scheduled_Open_Quantity
}
where base.PurchasingCompletenessStatus is initial
