@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZSHIFTCODE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SHIFTCODE
  provider contract transactional_query
  as projection on ZR_SHIFTCODE
  association [1..1] to ZR_SHIFTCODE as _BaseEntity on $projection.PeriodYear = _BaseEntity.PeriodYear and $projection.PeriodMonth = _BaseEntity.PeriodMonth
{
  key PeriodYear,
  key PeriodMonth,
  key Shiftcode,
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
  _BaseEntity
}
