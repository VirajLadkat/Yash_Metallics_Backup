@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTSAVEBOXINV_C'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_SAVEBOXINV_C
  as select from zdt_saveboxinv_c
  
  association to parent ZR_DTSAVEBOXINV as _Heads
    on _Heads.UUID = $projection.UUID
    and _Heads.Invoice = $projection.Invoice
  
{
  key uuid as UUID,
  key cuuid as Cuuid,
  invoice as Invoice,
  dates as Dates,
  customer_name as CustomerName,
  box_name as BoxName,
  box_serialno as BoxSerialno,
  box_quantity as BoxQuantity,
  item_weight as ItemWeight,
  box_weight as BoxWeight,
  packing_no as PackingNo,
  net_weight as NetWeight,
  gross_weight as GrossWeight,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  
  _Heads
}
