@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTCHARGEUSER'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTCHARGEUSER
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_DTCHARGEUSER
  association [1..1] to ZR_DTCHARGEUSER as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT and $projection.EMPLOYEEID = _BaseEntity.EMPLOYEEID
{
  key Plant,
  key Employeeid,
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
  Employeename,
  _BaseEntity
}
