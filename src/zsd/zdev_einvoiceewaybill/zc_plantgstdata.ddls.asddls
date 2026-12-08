@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZPLANTGSTDATA'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_PLANTGSTDATA
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_PLANTGSTDATA
  association [1..1] to ZR_PLANTGSTDATA as _BaseEntity on $projection.COMPANYCODE = _BaseEntity.COMPANYCODE and $projection.PLANT = _BaseEntity.PLANT
{
  key Companycode,
  key Plant,
  Gstin,
  Region,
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
