@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTDISPMEMO_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DISPMEMO_CBO
  provider contract transactional_query
  as projection on ZR_DISPMEMO_CBO
  association [1..1] to ZR_DISPMEMO_CBO as _BaseEntity on $projection.MenUUID = _BaseEntity.MenUUID
{
  key MenUUID,
  MenoNo,
  MemoDate,
  VendorName,
  Vehicleno,
  Remark,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity,
  _Item : redirected to composition child ZC_DISPMEMO_ITM
  
}
