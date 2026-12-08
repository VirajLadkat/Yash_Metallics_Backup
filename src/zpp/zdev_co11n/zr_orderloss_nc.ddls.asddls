@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTORDERLOSS_NC'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_ORDERLOSS_NC
  as select from zdt_orderloss_nc
  
  association to parent ZR_ORDERLOSS_NP as _Head on _Head.UUID = $projection.UUID
  and _Head.Productionorderno1 = $projection.Productionorderno1
  and _Head.Workcenter = $projection.Workcenter
  and _Head.Operationno = $projection.Operationno
  
{
  key uuid as UUID,
  key productionorderno1 as Productionorderno1,
  key operationno as Operationno,
  key workcenter as Workcenter,
  key cuuid as Cuuid,
  lossname as Lossname,
  losstime as Losstime,
  remark as Remark,
  @Semantics.user.createdBy: true
  created_by as CreatedBy,
  @Semantics.systemDateTime.createdAt: true
  created_at as CreatedAt,
  @Semantics.user.lastChangedBy: true
  last_changed_by as LastChangedBy,
  @Semantics.systemDateTime.lastChangedAt: true
  last_changed_at as LastChangedAt,
  _Head
}
