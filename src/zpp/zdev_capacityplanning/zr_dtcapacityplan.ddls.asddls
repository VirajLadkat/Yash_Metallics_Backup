@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCAPACITYPLAN'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTCAPACITYPLAN
  as select from zdt_capacityplan
{
key srno as Srno,
  key plant as Plant,
  key workcenter as Workcenter,
  key material as Material,
  key operation as Operation,
  operationtext as Operationtext,
  workcentergroup as Workcentergroup,
  manualmachine as Manualmachine,
  rbcell as Rbcell,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedon as Lastchangedon
}
