@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZPLANTFURNACE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_PLANTFURNACE
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_PLANTFURNACE
  association [1..1] to ZR_PLANTFURNACE as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT and $projection.FURNACE = _BaseEntity.FURNACE
{
  key Plant,
  key Furnace,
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
