@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Freight Supplier Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_FREIGHT_SUPPLIER
  as select from I_PurOrdItmPricingElementAPI01
{
  key PurchaseOrder,
  key PurchaseOrderItem,
  key PricingDocument,
  key PricingDocumentItem,
  key PricingProcedureStep,
  key PricingProcedureCounter,
      FreightSupplier,
      ConditionType,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      ConditionAmount,
      ConditionRateValue,
      ConditionCurrency
}
where ConditionType = 'FVA1 '
