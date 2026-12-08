@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTWORKORD_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_WORKORD_CBO
  as select from ZDT_WORKORD_CBO
{
  key uuid as UUID,
  service_material as ServiceMaterial,
  non_valuated_material as NonValuatedMaterial,
  plant as Plant,
  work_order_no as WorkOrderNo,
  work_order_date as WorkOrderDate,
  workvalidfrom as Workvalidfrom,
  workvalidto as Workvalidto,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
