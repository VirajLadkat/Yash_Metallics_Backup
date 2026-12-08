@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTCAPACITYWD'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTCAPACITYWD
  provider contract transactional_query
  as projection on ZR_DTCAPACITYWD
  association [1..1] to ZR_DTCAPACITYWD as _BaseEntity on $projection.Month1 = _BaseEntity.Month1 and $projection.Year1 = _BaseEntity.Year1
{
  key Srno,
  key Month1,
  key Year1,
  Workingdays,  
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
  Lastchangedon,
  _BaseEntity
}
