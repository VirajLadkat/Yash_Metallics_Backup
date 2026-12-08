@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTVEHICLENOCBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_VEHICLENOCBO
  provider contract transactional_query
  as projection on ZR_VEHICLENOCBO
  association [1..1] to ZR_VEHICLENOCBO as _BaseEntity on $projection.VehicleNo = _BaseEntity.VehicleNo and $projection.Sr_NO = _BaseEntity.Sr_NO
{
  
  key Sr_NO,

  key VehicleNo,
  
//  TransporterName,
  
  Createdby,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity
}
