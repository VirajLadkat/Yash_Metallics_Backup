@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZHEAT_USR_DTL'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_HEAT_USR_DTL
  as select from ZDT_HEAT_USR_DTL
{
  key user1 as User1,
  key plant as Plant,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
