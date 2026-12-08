@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTMACHINE_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_MACHINE_CBO
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_MACHINE_CBO
  association [1..1] to ZR_MACHINE_CBO as _BaseEntity on $projection.COMPANYCODE = _BaseEntity.COMPANYCODE and $projection.PLANT = _BaseEntity.PLANT and $projection.MACHINE = _BaseEntity.MACHINE
{
  key Companycode,
  key Plant,
  key Machine,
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
