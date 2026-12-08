@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Entity set for machinewise'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZPC_MATERIALWISE_FORM
  provider contract transactional_query
  as projection on I_ReservationDocumentItemTP as item

  association [0..1] to I_ReservationDocumentTP as _head          on  item.Reservation = _head.Reservation


{
  key item.Reservation,
  key item.ReservationItem,
  key item.RecordType,
      item.Product,
      item.BaseUnit,
      item.Plant,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      item.ResvnItmRequiredQtyInBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      item.ResvnItmWithdrawnQtyInBaseUnit,
      item.YY1_MACHINESPLANT_RES,
      item.YY1_Remark_Reservation_RES,
      item.YY1_TechincalSpec_RES,
      
      _head
}

