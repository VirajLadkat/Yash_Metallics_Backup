@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTDISPMEMO_PRC'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_DISPMEMO_PRC
  as select from zdt_dispmemo_prc
  
   association to parent ZR_DISPMEMO_ITM as _Item
  on  $projection.UUID    = _Item.UUID
  and $projection.ItmUUID = _Item.ItmUUID

association [1..1] to ZR_DISPMEMO_CBO as _Header
  on  $projection.UUID = _Header.MenUUID
   
{
  key uuid as UUID,
  key itm_uuid as ItmUUID,
  key prc_uuid as PrcUUID,
  process_type as ProcessType,
  contractor as Contractor,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  uom as UOM,
  @Semantics.quantity.unitOfMeasure: 'UOM'
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  qty as Qty,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  _Header,
  _Item
}
