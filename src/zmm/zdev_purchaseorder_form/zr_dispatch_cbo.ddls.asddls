@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDISPATCH_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DISPATCH_CBO
  as select from ZDT_DISPATCH_CBO
{
  key sr_no as SrNo,
  dispatch as Dispatch,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
