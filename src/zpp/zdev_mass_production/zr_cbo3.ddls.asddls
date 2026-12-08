@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCBO3'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CBO3
  as select from ZDT_CBO3
{
  key uiid as Uiid,
  ordertype as Ordertype,
  operation as Operation,
  operationtext as Operationtext,
  plant as Plant,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
