@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTREMARK_TECH'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_REMARK_TECH
  provider contract transactional_query
  as projection on ZR_REMARK_TECH
  association [1..1] to ZR_REMARK_TECH as _BaseEntity on $projection.RESERVATIONDOCUMENT = _BaseEntity.RESERVATIONDOCUMENT and $projection.RESERVATIONITEM = _BaseEntity.RESERVATIONITEM
{
  key ReservationDocument,
  key ReservationItem,
  Dept,
  Machine,
  Remark,
  TechnicalSpecification,
  consumption,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  _BaseEntity
}
