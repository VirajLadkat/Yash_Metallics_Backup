@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZHEAT_USR_DTL'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_HEAT_USR_DTL
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_HEAT_USR_DTL
  association [1..1] to ZR_HEAT_USR_DTL as _BaseEntity on $projection.USER1 = _BaseEntity.USER1 and $projection.PLANT = _BaseEntity.PLANT
{
  key User1,
  key Plant,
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
