@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection Entity Reservation Open Items VH'
@ObjectModel.modelingPattern: #ANALYTICAL_QUERY
@ObjectModel.supportedCapabilities: [#ANALYTICAL_QUERY]
define view entity zpc_reservation_vh
  provider contract transactional_query
  as projection on I_ReservationDocumentItemTP as item

  association [0..1] to I_ReservationDocumentTP as _head     on  _head.Reservation = item.Reservation

  association [0..1] to I_ProductDescription    as _ProdText on  item.Product       = _ProdText.Product
                                                             and _ProdText.Language = $session.system_language
{

  key item.Reservation,
  key item.ReservationItem,
  key item.RecordType,
      item.Product                 as Material,
      item.Plant,
      item.StorageLocation,
      item.GoodsMovementType,
      item.MatlCompRequirementDate as RequirementDate,
      item.GoodsMovementIsAllowed,
      item.ReservationItmIsMarkedForDeltn,
      item.ReservationItemIsFinallyIssued,
      _ProdText,
      _head
}
where
      item.GoodsMovementIsAllowed         = 'X'
  and item.ReservationItmIsMarkedForDeltn is initial
  and item.ReservationItemIsFinallyIssued is initial
