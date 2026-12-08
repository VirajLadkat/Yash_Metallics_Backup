@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTORDERLOSSP'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_ORDERLOSSP
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_ORDERLOSSP
  association [1..1] to ZR_ORDERLOSSP as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.PRODUCTIONORDERNO1 = _BaseEntity.PRODUCTIONORDERNO1 and $projection.OPERATIONNO = _BaseEntity.OPERATIONNO and $projection.WORKCENTER = _BaseEntity.WORKCENTER
{
  key UUID,
  key Productionorderno1,
  key Operationno,
  key Workcenter,
  Confirmationno,
  Confirmationgroup,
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
