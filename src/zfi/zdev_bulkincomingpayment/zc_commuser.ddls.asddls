@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTCOMMUSER'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_COMMUSER
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_COMMUSER
  association [1..1] to ZR_COMMUSER as _BaseEntity on $projection.TENANTURL = _BaseEntity.TENANTURL and $projection.COMMUSER = _BaseEntity.COMMUSER
{
  key Tenanturl,
  key Commuser,
  Password,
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
  _BaseEntity
}
