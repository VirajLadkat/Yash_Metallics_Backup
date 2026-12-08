@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTINCOMINGGLS000'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTINCOMINGGLS000
  as select from zdt_incominggls
{
  key companycode as Companycode,
  key incominggl as Incominggl,
  maingl as MainGL,
  housebank as Housebank,
  housebankaccount as Housebankaccount,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
