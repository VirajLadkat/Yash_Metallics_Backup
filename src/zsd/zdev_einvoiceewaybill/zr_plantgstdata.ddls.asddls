@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZPLANTGSTDATA'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_PLANTGSTDATA
  as select from ZDT_PLANTGSTDATA
{
  key companycode as Companycode,
  key plant as Plant,
  gstin as Gstin,
  region as Region,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat
}
