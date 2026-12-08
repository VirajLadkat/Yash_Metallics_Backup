@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZCASTING_ITM000'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_CASTING_ITM
  as select from zdt_casting_itm
  
  
  association to parent ZR_CASTING_HDR as _Head on _Head.UUID = $projection.UUID
  and _Head.Castweightdate = $projection.Castweightdate
  and _Head.Plant = $projection.Plant
  and _Head.Material = $projection.Material
  
{
  key uuid as UUID,
  key castweightdate as Castweightdate,
  key plant as Plant,
  key material as Material,
  key srno as Srno,
  weight as Weight,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  weightunit as Weightunit,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat,
  _Head
}
