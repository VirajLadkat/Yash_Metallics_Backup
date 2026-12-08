@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface for Material document item'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_MATERIAL_DOCUMENT_ITEM as select from I_MaterialDocumentItem_2
{
    key MaterialDocumentYear,
    key MaterialDocument,
    key MaterialDocumentItem,
    Material,
    Plant,
    Supplier,
    GoodsMovementType,
    @Semantics.quantity.unitOfMeasure: 'EntryUnit'
    QuantityInEntryUnit,
    EntryUnit,
    PurchaseOrder,
    PurchaseOrderItem
}
where GoodsMovementType = '101'
  and GoodsMovementIsCancelled = ''
