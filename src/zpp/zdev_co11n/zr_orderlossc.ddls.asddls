@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZORDERLOSSC'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_ORDERLOSSC
  as select from ZDT_ORDERLOSSC
{
  key uuid as UUID,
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
  last_changed_at as LastChangedAt
}
