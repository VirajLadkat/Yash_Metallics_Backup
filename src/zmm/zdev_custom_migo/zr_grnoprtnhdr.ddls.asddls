@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGRNOPRTNHDR'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GRNOPRTNHDR
  as select from zdt_grnoprtnhdr
  
   composition [0..*] of ZR_GRNOPRTITM as _Operations
{
  key plant as Plant,
  key supplier as Supplier,
  key postingdate as Postingdate,
  key purchaseorder as Purchaseorder,
  suppliername as Suppliername,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  _Operations
}
