@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for PO OPERATIONWISE VH'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_POOPERATIONWISE_VH 
    as select distinct from I_PurchaseOrderAPI01
{
    key PurchaseOrder,
      PurchaseOrderType,
      Supplier
}
where PurchaseOrderType = 'ZSB1'
   or PurchaseOrderType = 'ZSB2'
   or PurchaseOrderType = 'ZSB3'
   or PurchaseOrderType = 'ZSB4'
