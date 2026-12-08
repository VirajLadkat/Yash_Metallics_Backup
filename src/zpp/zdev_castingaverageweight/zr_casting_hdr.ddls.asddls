@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCASTING_HDR000'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CASTING_HDR
  as select from zdt_casting_hdr
  
  composition [0..*] of ZR_CASTING_ITM as _Weights
{
  key uuid as UUID,
  key castweightdate as Castweightdate,
  key plant as Plant,
  key material as Material,
  materialdescription as Materialdescription,
  employeename as Employeename,
  remark      as Remark,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat,
  _Weights
}
