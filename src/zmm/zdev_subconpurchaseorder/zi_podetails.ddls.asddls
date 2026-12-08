@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition to fetch the latest Purchase Orders'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PODetails
 as select from I_PurchaseOrderAPI01    as Header
  inner join   I_PurchaseOrderItemAPI01 as Item on Header.PurchaseOrder = Item.PurchaseOrder
{
  key Header.PurchaseOrder,
      Header.PurchaseOrderDate,
      Header.Supplier,
      Item.Material,
      Item.Plant,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
//      sum( Item.OrderQuantity )        as TotalPOQuantity,
      Item.OrderQuantity      as TotalPOQuantity,
      Item.PurchaseOrderQuantityUnit,

     
      @Semantics.amount.currencyCode: 'DocumentCurrency'
//      sum( Item.NetPriceAmount )       as TotalPORateAmount, 
      Item.NetPriceAmount       as TotalPORateAmount, 
      Item.DocumentCurrency
}

group by
  Header.PurchaseOrder,
  Header.PurchaseOrderDate,
  Header.Supplier,
  Item.Material,
  Item.Plant,
  Item.PurchaseOrderQuantityUnit,
  Item.DocumentCurrency,
  Item.NetPriceAmount,
  Item.OrderQuantity
