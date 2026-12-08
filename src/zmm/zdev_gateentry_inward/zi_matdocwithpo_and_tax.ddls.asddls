@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document data with PO and Tax'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATDOCWITHPO_AND_TAX
  as select from ZI_MATDOC_WITHPO as a
  association [0..1] to ZI_MM_PORTAL_02 as _po on  _po.PurchaseOrder     = a.PurchaseOrder
                                               and _po.PurchaseOrderItem = a.PurchaseOrderItem
{
  key a.MaterialDocumentYear,
  key a.MaterialDocument,
  key a.MaterialDocumentItem,
      a.Plant,
      a.StorageLocation,
      a.Supplier,
      a.GoodsMovementType,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      @Aggregation.default: #SUM
      a.QuantityInEntryUnit,
      a.EntryUnit,
      a.PostingDate,
      a.DocumentDate,
      a.GoodsMovementIsCancelled,
      a.PurchaseOrder,
      a.PurchaseOrderItem,
      a.ProductDescription,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.RequiredQuantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.WithdrawnQuantity,
      a.BaseUnit,
      a.IN_SubcontrgDocNmbr,
      a.IN_SubcontractingDocumentItem,
      a.PurchaseOrderItemText,
      a.PurchaseOrderItemCategory,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      a.OrderQuantity,
      a.PurchaseOrderQuantityUnit,
      a.Material,
      a.Material_1,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      _po.NetAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      _po.GrossAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      _po.NetPriceAmount,
      _po.TaxCode,
      _po.BR_NCM,
      _po.PurchaseOrderType,
      _po.ReleaseIsNotCompleted,
      _po.Supplier as Supplier_1,
      _po.PlantName,
      _po.PlantCity as CityName,
      _po.PlantDistrictName as DistrictName,
      _po.PlantStreetName as StreetName,
      _po.PlantStreetPrefixName1 as StreetPrefixName1,
      _po.PlantStreetPrefixName2 as StreetPrefixName2,
      _po.PostalCode,
      _po.MaterialGroup,
      _po.IsCompletelyDelivered,
      _po.InvoiceIsGoodsReceiptBased,
      _po.GoodsReceiptIsExpected,
      _po.ProfitCenter,
      _po.StockType,
      _po.PurchaseOrderDate,
      _po.SupplierName,
      _po.SupplierCity as CityName_1,
      _po.SupplierDistrictName as DistrictName_1,
      _po.SupplierPostalCode as PostalCode_1,
      _po.SupplierStreetName as StreetName_1,
      _po.SupplierStreetPrefixName1 as StreetPrefixName1_1,
      _po.SupplierStreetPrefixName2 as StreetPrefixName2_1,
      _po.igst,
      _po.cgst,
      _po.sgst,
      _po.DocumentCurrency,
      _po.YY1_AdditionalDescrip1_PDI,
      _po.YY1_ItemText_PDI,
      a.Component_Ratio,
      cast( a.RequiredQuantity as abap.fltp ) / cast( a.Component_Ratio as abap.fltp ) as Main_Component_Ratio
}
