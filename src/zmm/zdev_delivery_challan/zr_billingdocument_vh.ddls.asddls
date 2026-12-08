@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Root View Entity BillingDoc ValueHelp'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_BILLINGDOCUMENT_VH as select from  ZDELIVERY_CHALLAN as vh

{
    
    key vh.BillingDocument
     
    
}
