@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTORDERLOSSP'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_ORDERLOSSP
  as select from ZDT_ORDERLOSSP
{
  key uuid as UUID,
  key productionorderno1 as Productionorderno1,
  key operationno as Operationno,
  key workcenter as Workcenter,
  confirmationno as Confirmationno,
  confirmationgroup as Confirmationgroup,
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
