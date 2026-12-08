@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDISPATCHBY'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DISPATCHBY
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_DISPATCHBY
  association [1..1] to ZR_DISPATCHBY as _BaseEntity on $projection.SRNO = _BaseEntity.SRNO
{
  key Srno,
  Dispatch,
  @Semantics: {
    User.Createdby: true
  }
  Createdby,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  Createdat,
  @Semantics: {
    User.Lastchangedby: true
  }
  Lastchangedby,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  Lastchangedat,
  _BaseEntity
}
