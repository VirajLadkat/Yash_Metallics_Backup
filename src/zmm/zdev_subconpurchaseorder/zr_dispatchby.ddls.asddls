@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDISPATCHBY'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DISPATCHBY
  as select from ZDT_DISPATCHBY
{
  key srno as Srno,
  dispatch as Dispatch,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat
}
