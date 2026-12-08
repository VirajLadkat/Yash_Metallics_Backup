@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTPACK_LST_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_PACK_LST_CBO
  as select from ZDT_PACK_LST_CBO
{
  key boxname as Boxname,
  box_width as BoxWidth,
  box_height as BoxHeight,
  box_length as BoxLength,
  box_weight as BoxWeight,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
