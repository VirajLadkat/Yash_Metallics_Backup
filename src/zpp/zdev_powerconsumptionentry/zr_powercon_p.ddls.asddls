@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTPOWERCON_P'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_POWERCON_P
  as select from zdt_powercon_p
  
 composition [0..*] of ZR_POWERCON_C as _Furnaces
 
{
  key uuid as UUID,
  key plant as Plant,
  key date1 as Date1,
  key shift as Shift,
  shiftcode as Shiftcode,
  initialreading as Initialreading,
  finalreading as Finalreading,
  totalunit as Totalunit,
  noofemp as Noofemp,
  totalmanhr as Totalmanhr,
  remark as Remark,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  _Furnaces
}
