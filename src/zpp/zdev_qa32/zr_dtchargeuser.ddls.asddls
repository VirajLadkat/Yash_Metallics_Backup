@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCHARGEUSER'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTCHARGEUSER
  as select from ZDT_CHARGEUSER
{
  key plant as Plant,
  key employeeid as Employeeid,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  employeename as Employeename
}
