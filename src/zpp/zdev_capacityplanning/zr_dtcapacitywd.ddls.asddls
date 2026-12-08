@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCAPACITYWD'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTCAPACITYWD
  as select from zdt_capacitywd
{
  key srno as Srno,
  key month1 as Month1,
  key year1 as Year1,
  workingdays as Workingdays,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedon as Lastchangedon
}
