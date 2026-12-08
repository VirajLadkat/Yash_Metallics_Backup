@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTDEPART_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'

@ObjectModel.dataCategory: #VALUE_HELP

@ObjectModel.representativeKey: 'Dept'
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.dataClass: #MASTER

@Search.searchable: true
@VDM.viewType: #BASIC

define root view entity ZR_DEPART_CBO
  as select from zdt_depart_cbo
{

   @Search.defaultSearchElement: true
  key dept as Dept,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@Metadata.allowExtensions: true
//@ObjectModel.sapObjectNodeType.name: 'ZDTDEPART_CBO'
//@EndUserText.label: '###GENERATED Core Data Service Entity'
//@ObjectModel.dataCategory: #VALUE_HELP
//@Search.searchable: true
//
//define root view entity ZR_DEPART_CBO 
//  as select from zdt_depart_cbo 
//{
//  @Search.defaultSearchElement: true
//  @Search.fuzzinessThreshold: 0.8
//  key dept as Dept,
//  
//  @Semantics.systemDateTime.createdAt: true
//  createdat as Createdat,
//  
//  @Semantics.user.createdBy: true
//  createdby as Createdby,
//  
//  @Semantics.user.localInstanceLastChangedBy: true
//  lastchangedby as Lastchangedby,
//  
//  @Semantics.systemDateTime.localInstanceLastChangedAt: true
//  lastchangedat as Lastchangedat
//}
