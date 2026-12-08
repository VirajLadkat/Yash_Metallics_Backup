@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTPOWERCONS_P'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_POWERCONS_P
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_POWERCONS_P
  association [1..1] to ZR_POWERCONS_P as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.PLANT = _BaseEntity.PLANT and $projection.DATE1 = _BaseEntity.DATE1 and $projection.SHIFT = _BaseEntity.SHIFT
{
  key UUID,
  key Plant,
  key Date1,
  key Shift,
  Shiftcode,
  Initialreading,
  Finalreading,
  Totalunit,
  Noofemp,
  Totalmanhr,
  Remark,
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
