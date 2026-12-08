@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZPOWERCONS_C'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_POWERCONS_C
  as select from zdt_powercons_c
{
  key uuid as UUID,
  furnace as Furnace,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat
}
