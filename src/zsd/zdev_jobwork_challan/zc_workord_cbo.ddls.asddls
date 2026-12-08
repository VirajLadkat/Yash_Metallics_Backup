@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTWORKORD_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_WORKORD_CBO
  provider contract transactional_query
  as projection on ZR_WORKORD_CBO
  association [1..1] to ZR_WORKORD_CBO as _BaseEntity on $projection.UUID = _BaseEntity.UUID
{
  key UUID,
  ServiceMaterial,
  NonValuatedMaterial,
  Plant,
  WorkOrderNo,
  WorkOrderDate,
  Workvalidfrom,
  Workvalidto,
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
