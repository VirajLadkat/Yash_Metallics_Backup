@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document data with PO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATDOC_DATA
  as select from I_MaterialDocumentItem_2 as a
  association [0..1] to I_ProductDescription_2      as _txt      on  a.Material    = _txt.Product
                                                                 and _txt.Language = $session.system_language
  association [0..*] to I_POSubcontractingCompAPI01 as _subconPO on  a.PurchaseOrder     = _subconPO.PurchaseOrder
                                                                 and a.PurchaseOrderItem = _subconPO.PurchaseOrderItem
                                                                 and a.Material          = _subconPO.Material
{
  key a.MaterialDocument,
  key cast( lpad( cast( a.MaterialDocumentItem as abap.char( 4 ) ), 6, '0' ) as abap.numc( 6 ) ) as MaterialDocumentItem,
  key a.MaterialDocumentYear,
      a.Material,
      a.Plant,
      a.StorageLocation,
      a.Supplier,
      a.GoodsMovementType,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      a.QuantityInEntryUnit,
      a.EntryUnit,
      a.PostingDate,
      a.DocumentDate,
      a.GoodsMovementIsCancelled,
      a.CompanyCodeCurrency,
      _txt.ProductDescription,
      _subconPO.PurchaseOrder,
      _subconPO.PurchaseOrderItem,
      _subconPO.BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      _subconPO.RequiredQuantity,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      _subconPO.WithdrawnQuantity
}
where
      a.GoodsMovementType            =  '541'
  and a.GoodsMovementIsCancelled     != 'X'
  and a.IssuingOrReceivingStorageLoc is not initial
