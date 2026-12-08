@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCOMMUSER'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_COMMUSER
  as select from ZDT_COMMUSER
{
  key tenanturl as Tenanturl,
  key commuser as Commuser,
  password as Password,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
