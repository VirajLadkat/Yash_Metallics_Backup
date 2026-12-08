@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTLOSSORDCONF'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_LOSSORDCONF
  as select from zdt_lossordconf
{
  key productionorderno1 as Productionorderno1,
  key operationno as Operationno,
  key workcenter as Workcenter,
  confirmationno as Confirmationno,
  confirmationgroup as Confirmationgroup,
  lossname as Lossname,
  losstime as Losstime,
  remark as Remark,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat
}
