@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCBO2'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CBO2
  as select from zdt_cbo2
{
  key uiid as Uiid,
  plant as Plant,
  workcenter as Workcenter,
  shifttime as Shifttime,
  uom,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
