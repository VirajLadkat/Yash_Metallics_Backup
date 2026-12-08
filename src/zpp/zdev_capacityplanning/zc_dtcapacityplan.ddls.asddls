@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTCAPACITYPLAN'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTCAPACITYPLAN
  provider contract transactional_query
  as projection on ZR_DTCAPACITYPLAN
  association [1..1] to ZR_DTCAPACITYPLAN as _BaseEntity on $projection.Plant = _BaseEntity.Plant and $projection.Workcenter = _BaseEntity.Workcenter and $projection.Material = _BaseEntity.Material and $projection.Operation = _BaseEntity.Operation
{
  key Srno,
  key Plant,
  key Workcenter,
  key Material,
  key Operation,
  Operationtext,
  Workcentergroup,
  Manualmachine,
  Rbcell,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedon,
  _BaseEntity
}
