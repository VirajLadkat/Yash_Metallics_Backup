@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTQA32_USER'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTQA32_USER
  provider contract transactional_query
  as projection on ZR_DTQA32_USER
  association [1..1] to ZR_DTQA32_USER as _BaseEntity on $projection.Plant = _BaseEntity.Plant and $projection.Employeeid = _BaseEntity.Employeeid
{
  key Plant,
  key Employeeid,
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
  Employeeanme,
  _BaseEntity
}
