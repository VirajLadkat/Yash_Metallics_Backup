@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZORDERLOSSC'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_ORDERLOSSC
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_ORDERLOSSC
  association [1..1] to ZR_ORDERLOSSC as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.CUUID = _BaseEntity.CUUID
{
  key UUID,
  key Cuuid,
  Lossname,
  Losstime,
  Remark,
  @Semantics: {
    User.Createdby: true
  }
  CreatedBy,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  CreatedAt,
  @Semantics: {
    User.Lastchangedby: true
  }
  LastChangedBy,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  LastChangedAt,
  _BaseEntity
}
