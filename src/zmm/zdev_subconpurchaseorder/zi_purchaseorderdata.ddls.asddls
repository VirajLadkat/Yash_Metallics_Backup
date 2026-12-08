@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Purchase Order Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PurchaseOrderData 
 as select distinct from I_PurchaseOrderAPI01 as Header
    inner join I_PurchaseOrderItemAPI01 as Item
      on Header.PurchaseOrder = Item.PurchaseOrder
{
  key Header.PurchaseOrder,
  key Item.Plant,
  key Header.CompanyCode,
      
      Header.PurchaseOrderType as POType 
}
