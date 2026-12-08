@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGSPPRTNR_CRD'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GSPPRTNR_CRD
  as select from ZDT_GSPPRTNR_CRD
{
  key gstin as Gstin,
  client_id as ClientID,
  client_secret as ClientSecret,
  username as Username,
  password as Password,
  einv_userid as EinvUserid,
  einv_password as EinvPassword,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat
}
