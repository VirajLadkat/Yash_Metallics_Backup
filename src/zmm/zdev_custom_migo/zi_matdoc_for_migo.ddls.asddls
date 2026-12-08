@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document data for MIGO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATDOC_FOR_MIGO
  as select from I_MaterialDocumentItem_2
{
  key MaterialDocumentYear,
  key MaterialDocument,
  key MaterialDocumentItem,
      PurchaseOrder,
      PurchaseOrderItem,
      Supplier,
      _MaterialDocumentHeader.ReferenceDocument,
      YY1_ShortQuantity_MMI,
      YY1_GateEntryNumber_MMI
}
