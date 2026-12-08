//@AbapCatalog.viewEnhancementCategory: [#NONE] 
//@AccessControl.authorizationCheck: #NOT_REQUIRED 
//@EndUserText.label: 'Billing Due List with Reference Delivery' 
//@Metadata.ignorePropagatedAnnotations: true
//
//define view entity ZI_SPLIT_BILLING as select from I_BillingDueListItem as dueList 
//  left outer join I_OutboundDelivery as Header 
//    on dueList.ReferenceSDDocument = Header.OutboundDelivery 
//  inner join I_DeliveryDocumentItem as Item 
//    on Header.OutboundDelivery = Item.DeliveryDocument 
//  left outer join I_BusinessPartner as _SoldToName 
//    on Header.SoldToParty = _SoldToName.BusinessPartner 
//  left outer join I_BusinessPartner as _ShipToName 
//    on Header.ShipToParty = _ShipToName.BusinessPartner 
//    
////   left outer join I_BillingDocument as billDoc
////   on billDoc.BillingDocument = Header.DeliveryDocument
//    
//   left outer join I_BillingDocumentItem as _billingItem
//  on  _billingItem.ReferenceSDDocument = Item.DeliveryDocument
//  and  _billingItem.ReferenceSDDocumentItem = Item.DeliveryDocumentItem
//  and _billingItem.BillingQuantityUnit = Item.DeliveryQuantityUnit
//   
//  
//{ 
//  key Header.OutboundDelivery, 
//  key Item.Product,
//  Item.Plant,
//  
//  Item.ReferenceSDDocument as SaleOrderNo,
//  Item.DeliveryDocumentItemText as ProductDescription,
//  
//  Header.BillingDocumentDate,
//  Header.DeliveryDate, 
//  Header.CreationDate, 
//  Header.SoldToParty, 
//  Header.ShipToParty, 
//  Header.OverallIntcoBillingStatus, 
//  Header.OverallGoodsMovementStatus, 
//  
//  Item.DeliveryQuantityUnit,
//  
//  @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
//  sum(Item.ActualDeliveryQuantity) as ActualDeliveryQuantity, 
//  
//
//  
//  _SoldToName.BusinessPartnerFullName as SoldToPartyName, 
//  _ShipToName.BusinessPartnerFullName as ShipToPartyName,
//  
//   _billingItem.BillingQuantityUnit,
//
//  @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
//  sum(_billingItem.BillingQuantity)  as BillingQuantity
//  
//} 
//where dueList.ReferenceSDDocumentCategory = 'J' 
//  and dueList.ReferenceSDDocumentType = 'LF'
//  and dueList.BillingDocumentType = 'F2'
//  and _billingItem.BillingDocumentType     = 'F2'
//
//group by
//  Header.OutboundDelivery,
//  Item.Product,
//  Item.ReferenceSDDocument,
//  Item.DeliveryDocumentItemText,
//  Header.BillingDocumentDate,
//  Header.DeliveryDate,
//  Header.CreationDate,
//  Header.SoldToParty,
//  Header.ShipToParty,
//  Header.OverallIntcoBillingStatus,
//  Header.OverallGoodsMovementStatus,
//  Item.DeliveryQuantityUnit,
//  Item.Plant,
//  _billingItem.BillingQuantity,
//    _billingItem.BillingQuantityUnit,
//  _SoldToName.BusinessPartnerFullName,
//  _ShipToName.BusinessPartnerFullName


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Billing Due List with Reference Delivery'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SPLIT_BILLING
  as select from ZI_SPLIT_DUE_DELIVERY as Due
    inner join I_OutboundDelivery as Header
      on Due.ReferenceSDDocument = Header.OutboundDelivery
    inner join I_DeliveryDocumentItem as Item
      on Item.DeliveryDocument = Header.OutboundDelivery
    left outer join I_BusinessPartner as _SoldToName
      on Header.SoldToParty = _SoldToName.BusinessPartner
    left outer join I_BusinessPartner as _ShipToName
      on Header.ShipToParty = _ShipToName.BusinessPartner
    left outer join ZI_SPLIT_BILLED_QTY as Billed
      on  Billed.ReferenceSDDocument     = Item.DeliveryDocument
      and Billed.ReferenceSDDocumentItem = Item.DeliveryDocumentItem
      and Billed.BillingQuantityUnit     = Item.DeliveryQuantityUnit
{
  key Header.OutboundDelivery,
  key Item.Product,
      Item.Plant,
      Item.ReferenceSDDocument            as SaleOrderNo,
      Item.DeliveryDocumentItemText       as ProductDescription,
      Header.BillingDocumentDate,
      Header.DeliveryDate,
      Header.CreationDate,
      Header.SoldToParty,
      Header.ShipToParty,
      Header.OverallIntcoBillingStatus,
      Header.OverallGoodsMovementStatus,
      Item.DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum(Item.ActualDeliveryQuantity)    as ActualDeliveryQuantity,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      sum(Billed.BilledQuantity)          as BillingQuantity,
      _SoldToName.BusinessPartnerFullName as SoldToPartyName,
      _ShipToName.BusinessPartnerFullName as ShipToPartyName
}
group by
  Header.OutboundDelivery,
  Item.Product,
  Item.Plant,
  Item.ReferenceSDDocument,
  Item.DeliveryDocumentItemText,
  Header.BillingDocumentDate,
  Header.DeliveryDate,
  Header.CreationDate,
  Header.SoldToParty,
  Header.ShipToParty,
  Header.OverallIntcoBillingStatus,
  Header.OverallGoodsMovementStatus,
  Item.DeliveryQuantityUnit,
  _SoldToName.BusinessPartnerFullName,
  _ShipToName.BusinessPartnerFullName
