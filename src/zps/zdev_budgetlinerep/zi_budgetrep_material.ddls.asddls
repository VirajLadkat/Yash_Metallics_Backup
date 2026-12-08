@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BUDGET LINE REPORT CDS-3'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BudgetRep_Material
  as select from I_MaterialDocumentItem_2 as matdoc

{
  key matdoc.PurchaseOrder,
  key matdoc.MaterialDocument,
  key matdoc.Plant,
      matdoc.PurchaseOrderItem,
      matdoc.MaterialDocumentItem,
      matdoc.EntryUnit,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      matdoc.QuantityInEntryUnit,
      matdoc.OrderPriceUnit,
      @Semantics.quantity.unitOfMeasure: 'orderpriceunit'
      matdoc.QtyInPurchaseOrderPriceUnit

}
