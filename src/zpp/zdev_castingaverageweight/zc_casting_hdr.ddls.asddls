@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCASTING_HDR000'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CASTING_HDR
  provider contract transactional_query
  as projection on ZR_CASTING_HDR
  association [1..1] to ZR_CASTING_HDR as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Castweightdate = _BaseEntity.Castweightdate and $projection.Plant = _BaseEntity.Plant and $projection.Material = _BaseEntity.Material
{
  key UUID,
  key Castweightdate,
  key Plant,
  key Material,
  Materialdescription,
  Employeename,
  Remark,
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
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity,
   _Weights: redirected to composition child ZC_CASTING_ITM
}
