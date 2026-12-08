@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTCBO3'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CBO3
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_CBO3
  association [1..1] to ZR_CBO3 as _BaseEntity on $projection.UIID = _BaseEntity.UIID
{
  key Uiid,
  Ordertype,
  Operation,
  Operationtext,
  Plant,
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
