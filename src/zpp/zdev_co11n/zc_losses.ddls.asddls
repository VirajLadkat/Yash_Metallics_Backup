@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTLOSSES'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_LOSSES
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_LOSSES
  association [1..1] to ZR_LOSSES as _BaseEntity on $projection.LOSS = _BaseEntity.LOSS
{
  key Loss,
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
