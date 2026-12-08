@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDISPATCH_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DISPATCH_CBO
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_DISPATCH_CBO
  association [1..1] to ZR_DISPATCH_CBO as _BaseEntity on $projection.SRNO = _BaseEntity.SRNO
{
  key SrNo,
  Dispatch,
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
