@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTQA32_USER'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTQA32_USER
  as select from zdt_qa32_user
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
  employeeanme as Employeeanme
}
