@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTMACHINE_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_MACHINE_CBO
  as select from zdt_machine_cbo
{
  key companycode as Companycode,
  key plant as Plant,
  key machine as Machine,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
