@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document data with PO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATDOC_WITHPO
  as select from ZI_MATDOC_DATA as a
  association [0..*] to ZI_BILLINGDOC            as _item   on  _item.ReferenceSDDocument     = a.MaterialDocument
                                                            and _item.ReferenceSDDocumentItem = a.MaterialDocumentItem
  association [0..1] to I_PurchaseOrderItemAPI01 as _poItem on  _poItem.PurchaseOrder     = a.PurchaseOrder
                                                            and _poItem.PurchaseOrderItem = a.PurchaseOrderItem
{
  key a.MaterialDocumentYear,
  key a.MaterialDocument,
  key a.MaterialDocumentItem,
      a.Plant,
      a.StorageLocation,
      a.Material,
      a.Supplier,
      a.GoodsMovementType,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      a.QuantityInEntryUnit,
      a.EntryUnit,
      a.PostingDate,
      a.DocumentDate,
      a.GoodsMovementIsCancelled,
      a.CompanyCodeCurrency,
      a.ProductDescription,
      a.PurchaseOrder,
      a.PurchaseOrderItem,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.RequiredQuantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.WithdrawnQuantity,
      a.BaseUnit,
      _item.BillingDocument                                                                as IN_SubcontrgDocNmbr,
      _item.BillingDocumentItem                                                            as IN_SubcontractingDocumentItem,
      _poItem.PurchaseOrderItemText,
      _poItem.PurchaseOrderItemCategory,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      _poItem.OrderQuantity,
      _poItem.PurchaseOrderQuantityUnit,
      _poItem.Material                                                                     as Material_1,
      cast( a.RequiredQuantity as abap.fltp ) / cast( _poItem.OrderQuantity as abap.fltp ) as Component_Ratio
}
where
  _poItem.PurchaseOrderItemCategory = '3'
