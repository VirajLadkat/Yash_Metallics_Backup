@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Data for Gate Out'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_OBD_DATA
  as select from    I_OutboundDeliveryItem as Item

    left outer join zdt_gateout_item       as _GOItem on  _GOItem.challan_no = Item.OutboundDelivery
                                                      and _GOItem.item_no    = Item.OutboundDeliveryItem

    left outer join I_Plant                as Plnt    on Plnt.Plant = Item.Plant

    left outer join I_ValuationArea        as _VArea  on _VArea.ValuationArea = Plnt.ValuationArea

    left outer join I_ProductDescription_2 as _desc   on  _desc.Product  = Item.Product
                                                      and _desc.Language = $session.system_language


{
  key Item.OutboundDelivery,
  key Item.OutboundDeliveryItem,
      Item.CreationDate,
      Item._OutboundDelivery.ShipToParty,
      Item._OutboundDelivery._ShipToParty.CustomerName,
      Item.Product,
      _desc.ProductDescription,
      Item.Plant,
      _VArea.CompanyCode,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      Item.ActualDeliveryQuantity,
      Item.DeliveryQuantityUnit,
      _GOItem.gate_out_no
}
where
      _GOItem.challan_no                          is null
  and Item._OutboundDelivery.DeliveryDocumentType = 'NL'
