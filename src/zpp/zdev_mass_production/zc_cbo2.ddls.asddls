@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTCBO2'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CBO2
  provider contract transactional_query
  as projection on ZR_CBO2
  association [1..1] to ZR_CBO2 as _BaseEntity on $projection.Uiid = _BaseEntity.Uiid
{
  key Uiid,
  Plant,
  Workcenter,
  Shifttime,
  uom,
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
