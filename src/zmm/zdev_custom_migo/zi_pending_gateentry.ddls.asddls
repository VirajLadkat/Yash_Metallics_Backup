//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Pending Gate Entries (No GR Posted Yet)'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_PENDING_GATEENTRY
//  as select distinct from zdt_gateentry_in         as a
//    left outer join       zdt_gtentry_item         as _Item   on _Item.gateentrynumber = a.gateentrynumber
//    left outer join       I_PurchaseOrderAPI01     as _po     on _po.PurchaseOrder = a.purchaseorder
//    left outer join       I_Plant                  as _Plant  on _Plant.Plant = a.plant
//    left outer join       I_MaterialDocumentItem_2 as _matdoc on  _matdoc.YY1_GateEntryNumber_MMI = a.gateentrynumber
//                                                              and _matdoc.PurchaseOrder           = _Item.purchaseorder
//                                                              and _matdoc.PurchaseOrderItem       = _Item.poitem
//{
//  key a.gateentrynumber as GateEntryNumber,
//      a.purchaseorder   as PurchaseOrder,
//      a.plant           as Plant,
//      _Plant.PlantName,
//      a.dcnumber        as DCNumber,
//      a.suppliername    as SupplierName,
//      a.transportername as TransporterName,
//      a.vehiclenumber   as VehicleNumber,
//      a.modeoftransport as ModeOfTransport,
//      _po.Supplier      as Supplier
//}
//where
//      _matdoc.YY1_GateEntryNumber_MMI is null
//  and a.purchaseorder                 is not initial


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pending Gate Entries (No GR Posted Yet)'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PENDING_GATEENTRY
  as select distinct from zdt_gateentry_in         as a
    left outer join       zdt_gtentry_item         as _Item   on  _Item.gateentrynumber = a.gateentrynumber
                                                              and _Item.purchaseorder   = a.purchaseorder
    left outer join       I_PurchaseOrderAPI01     as _po     on  _po.PurchaseOrder = a.purchaseorder
    left outer join       I_Plant                  as _Plant  on  _Plant.Plant = a.plant
    left outer join       I_MaterialDocumentItem_2 as _matdoc on  _matdoc.YY1_GateEntryNumber_MMI = a.gateentrynumber
                                                              and _matdoc.PurchaseOrder           = _Item.purchaseorder
                                                              and _matdoc.PurchaseOrderItem       = _Item.poitem
{
  key a.gateentrynumber as GateEntryNumber,
  key a.purchaseorder   as PurchaseOrder,
      a.plant           as Plant,
      _Plant.PlantName,
      a.dcnumber        as DCNumber,
      a.suppliername    as SupplierName,
      a.deliverynote    as DeliveryNote,
      a.transportername as TransporterName,
      a.vehiclenumber   as VehicleNumber,
      a.modeoftransport as ModeOfTransport,
      _po.Supplier      as Supplier
}
where
      _matdoc.YY1_GateEntryNumber_MMI is null
  and a.purchaseorder                 is not initial


