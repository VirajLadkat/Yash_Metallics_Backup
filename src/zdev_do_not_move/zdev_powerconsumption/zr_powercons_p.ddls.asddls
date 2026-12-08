@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTPOWERCONS_P'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_POWERCONS_P
  as select from ZDT_POWERCONS_P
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
  lastchangedat as Lastchangedat
}
