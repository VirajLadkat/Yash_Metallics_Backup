@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZSCRPMATERIAL'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SCRPMATERIAL
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_SCRPMATERIAL
  association [1..1] to ZR_SCRPMATERIAL as _BaseEntity on $projection.SRNO = _BaseEntity.SRNO and $projection.MATERIAL = _BaseEntity.MATERIAL
{
  key Srno,
  key Material,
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
