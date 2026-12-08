@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTVEHICLENOCBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_VEHICLENOCBO
  as select from zdt_vehiclenocbo
{ 
  key sr_no as Sr_NO,
  key vehicle_no as VehicleNo,
//  transportername as TransporterName,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.lastChangedAt: true
  locallastchangedat as Locallastchangedat
}
