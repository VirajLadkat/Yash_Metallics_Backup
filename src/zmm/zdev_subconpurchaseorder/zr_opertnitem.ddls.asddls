@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZOPERTNITEM'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_OPERTNITEM
  as select from zdt_opertnitem
  
 association to parent ZR_OPERTNHEADER as _Head
    on  $projection.UUID          = _Head.UUID
    and $projection.Material      = _Head.Material
    and $projection.Supplier      = _Head.Supplier
    and $projection.CastingVendor = _Head.CastingVendor
 
  
{
  key uuid as UUID,
  key material as Material,
  key operationsrno as Operationsrno,
  key operationdescription as Operationdescription,
  key supplier    as Supplier,
  key castingvendor as CastingVendor,
  price as Price,
  boringquantity as BoringQuantity,
  uom   as UoM,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  _Head
}
