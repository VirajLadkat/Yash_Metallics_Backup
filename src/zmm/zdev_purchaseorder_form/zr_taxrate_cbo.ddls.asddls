@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTTAXRATE_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_TAXRATE_CBO
  as select from zdt_taxrate_cbo
{
  key taxcode as Taxcode,
  igstrate as Igstrate,
  sgstrate as Sgstrate,
  cgstrate as Cgstrate,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
