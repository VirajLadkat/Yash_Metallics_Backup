@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pricing Codition in PO for MIRO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PRICINGCODITION
  as select from I_PurOrdItmPricingElementAPI01
  //  association [0..1] to I_PurchaseOrderItemAPI01 as _poItem on
{
  key PurchaseOrder,
  key PurchaseOrderItem,
  key PricingDocument,
  key PricingDocumentItem,
      ConditionType,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      ConditionAmount                                                                                        as TotalAmount,
      ConditionCurrency,
      PricingProcedureStep,
      PricingProcedureCounter,
      FreightSupplier,
      ConditionCategory,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      _PurchaseOrderItem.OrderQuantity,
      _PurchaseOrderItem.PurchaseOrderQuantityUnit,
      cast( ConditionAmount as abap.dec(23,3) ) / cast( _PurchaseOrderItem.OrderQuantity as abap.dec(13,3) ) as ConditionAmount
}
where
  (
       ConditionType = 'ZPAC' //Packaging Charges
    or ConditionType = 'ZPOT' //Port Charges
    or ConditionType = 'ZAGE' //Agent Charges
    or ConditionType = 'ZLAU' //Loading & Unloading Charges
    or ConditionType = 'ZCRI' //Carrier Charges
    or ConditionType = 'FVA1' //Frieght Charges

  )
