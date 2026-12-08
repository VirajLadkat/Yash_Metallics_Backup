@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZHEATDETAILUSER'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_HEATDETAILUSER
  as select from zheatdetailuser
{
  key user1 as User1,
  key plant1 as Plant1,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
