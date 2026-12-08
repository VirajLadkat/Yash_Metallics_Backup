@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZSCRPMATERIAL'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_SCRPMATERIAL
  as select from ZDT_SCRPMATERIAL
{
  key srno as Srno,
  key material as Material,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat
}
