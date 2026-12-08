@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Pricing element'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_PricingElement
  as select from I_PurOrdItmPricingElementAPI01
{
    key PurchaseOrder,
    key PurchaseOrderItem,
    key ConditionType
   
}
