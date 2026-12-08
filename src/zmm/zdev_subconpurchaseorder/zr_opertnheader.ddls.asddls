@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZOPERTNHEADER'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_OPERTNHEADER
  as select from zdt_opertnheader
  
  composition [0..*] of ZR_OPERTNITEM as _Operations
{
  key uuid as UUID,
  key material as Material,
  key supplier    as Supplier,
  key castingvendor as CastingVendor,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  _Operations
}
