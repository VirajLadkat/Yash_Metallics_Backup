define view entity ZC_ZCO11NHEATNOLOGIC
  as select from ZI_ZCO11NHEATNOLOGIC
  association [1..1] to ZI_ZCO11NHEATNOLOGIC as _BaseEntity
    on $projection.ProductionOrder = _BaseEntity.ProductionOrder
{
  @EndUserText: {
    label: 'Production Order',
    quickInfo: 'Production Order'
  }
  key ProductionOrder,

  @EndUserText: {
    label: 'Reservation',
    quickInfo: 'Reservation Number'
  }
  Reservation,

  @EndUserText: {
    label: 'Reservation Item',
    quickInfo: 'Reservation Item'
  }
  ReservationItem,

  @EndUserText: {
    label: 'Production Order Type',
    quickInfo: 'Production Order Type'
  }
  ProductionOrderType,

  @EndUserText: {
    label: 'Component Description',
    quickInfo: 'Material Component Description'
  }
  MaterialComponentText,

  @EndUserText: {
    label: 'Material',
    quickInfo: 'Material Number'
  }
  Material,

  @EndUserText: {
    label: 'Plant',
    quickInfo: 'Plant'
  }
  Plant,

  @EndUserText: {
    label: 'MRP Responsible',
    quickInfo: 'MRP Responsible'
  }
  MRPResponsible,

  @EndUserText: {
    label: 'MRP Controller',
    quickInfo: 'MRP Controller'
  }
  MRPController,

  _BaseEntity
}
