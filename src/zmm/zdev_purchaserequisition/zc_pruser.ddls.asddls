@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZPRUSER'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_PRUSER
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_PRUSER
  association [1..1] to ZR_PRUSER as _BaseEntity on $projection.REQUISITIONERNAME = _BaseEntity.REQUISITIONERNAME
{
  key Requisitionername,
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
