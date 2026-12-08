@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTLOGO_INFO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_LOGO_INFO
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_LOGO_INFO
  association [1..1] to ZR_LOGO_INFO as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT
{
  key Plant,
  CompanyCode,
  CompanyName,
  CompanyAddress,
  CompanyGstin,
  CompanyPan,
  CompanyEmail,
  LogoBase64,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  Createdat,
  @Semantics: {
    User.Createdby: true
  }
  Createdby,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  Lastchangedby,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Lastchangedat,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Locallastchangedat,
  _BaseEntity
}
