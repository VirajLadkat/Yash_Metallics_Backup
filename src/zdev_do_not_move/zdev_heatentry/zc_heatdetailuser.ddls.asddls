@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZHEATDETAILUSER'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_HEATDETAILUSER
  provider contract transactional_query
  as projection on ZR_HEATDETAILUSER
  association [1..1] to ZR_HEATDETAILUSER as _BaseEntity on $projection.User1 = _BaseEntity.User1 and $projection.Plant1 = _BaseEntity.Plant1
{
  key User1,
  key Plant1,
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
