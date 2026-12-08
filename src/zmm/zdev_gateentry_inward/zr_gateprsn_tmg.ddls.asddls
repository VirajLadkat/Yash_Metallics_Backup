@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGATEPRSN_TMG'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GATEPRSN_TMG
  as select from ZDT_GATEPRSN_TMG
{
  key plant as Plant,
  key gatepersonname as Gatepersonname,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.lastChangedAt: true
  locallastchangedat as Locallastchangedat
}
