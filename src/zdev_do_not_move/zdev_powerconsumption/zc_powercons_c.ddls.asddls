@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZPOWERCONS_C'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_POWERCONS_C
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_POWERCONS_C
  association [1..1] to ZR_POWERCONS_C as _BaseEntity on $projection.UUID = _BaseEntity.UUID
{
  key UUID,
  Furnace,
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
