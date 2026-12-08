@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTORDERLOSS_NC'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_ORDERLOSS_NC
//  provider contract transactional_query
  as projection on ZR_ORDERLOSS_NC
  association [1..1] to ZR_ORDERLOSS_NC as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Productionorderno1 = _BaseEntity.Productionorderno1 and $projection.Operationno = _BaseEntity.Operationno and $projection.Workcenter = _BaseEntity.Workcenter and $projection.Cuuid = _BaseEntity.Cuuid
{
  key UUID,
  key Productionorderno1,
  key Operationno,
  key Workcenter,
  key Cuuid,
  Lossname,
  Losstime,
  Remark,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.lastChangedBy: true
  }
  LastChangedBy,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  _BaseEntity,
   _Head: redirected to parent ZC_ORDERLOSS_NP
}
