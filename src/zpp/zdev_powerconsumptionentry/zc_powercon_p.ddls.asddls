@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTPOWERCON_P'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_POWERCON_P
  provider contract transactional_query
  as projection on ZR_POWERCON_P
  association [1..1] to ZR_POWERCON_P as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Plant = _BaseEntity.Plant and $projection.Date1 = _BaseEntity.Date1 and $projection.Shift = _BaseEntity.Shift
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
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.lastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  Lastchangedat,
  _BaseEntity,
  /* Associations */
  _Furnaces: redirected to composition child ZC_POWERCON_C
}
