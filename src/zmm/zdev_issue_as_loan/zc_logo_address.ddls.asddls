@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZLOGO_ADDRESS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_LOGO_ADDRESS
  provider contract transactional_query
  as projection on ZR_LOGO_ADDRESS
  association [1..1] to ZR_LOGO_ADDRESS as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT
{
  key Plant,
  CompanyCode,
  CompanyName,
  CompanyAddress,
  CompanyGstin,
  CompanyPan,
  CompanyEmail,
  FormCode,
  LogoBase64,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity
}
