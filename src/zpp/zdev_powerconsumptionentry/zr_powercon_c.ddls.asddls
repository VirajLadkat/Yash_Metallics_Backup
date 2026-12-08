@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTPOWERCON_C'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_POWERCON_C
  as select from zdt_powercon_c
  
  association to parent ZR_POWERCON_P as _Head on _Head.UUID = $projection.UUID
  and _Head.Plant = $projection.Plant
  and _Head.Date1 = $projection.Date1
  and _Head.Shift = $projection.Shift
{
  key uuid as UUID,
  key plant as Plant,
  key date1 as Date1,
  key shift as Shift,
  key furnace as Furnace,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  _Head
}
