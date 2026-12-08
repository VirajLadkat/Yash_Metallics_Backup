@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTDISPMEMO_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DISPMEMO_CBO
  as select from zdt_dispmemo_cbo
   composition [0..*] of ZR_DISPMEMO_ITM as _Item
{
  key men_uuid as MenUUID,
  meno_no as MenoNo,
  memo_date as MemoDate,
  vendor_name as VendorName,
  vehicleno as Vehicleno,
  remark  as Remark,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.lastChangedAt: true
  locallastchangedat as Locallastchangedat,
  _Item
}
