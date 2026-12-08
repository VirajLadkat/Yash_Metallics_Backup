@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZSHIFTCODE'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_SHIFTCODE
  as select from zdt_shiftcode
{
  key period_year as PeriodYear,
  key period_month as PeriodMonth,
  key shiftcode as Shiftcode,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat
}
