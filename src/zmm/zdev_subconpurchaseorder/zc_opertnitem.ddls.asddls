@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZOPERTNITEM'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_OPERTNITEM
 
  as projection on ZR_OPERTNITEM
  association [1..1] to ZR_OPERTNITEM as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Material = _BaseEntity.Material and $projection.Supplier = _BaseEntity.Supplier and $projection.CastingVendor = _BaseEntity.CastingVendor and $projection.Operationsrno = _BaseEntity.Operationsrno and $projection.Operationdescription = _BaseEntity.Operationdescription
{
  key UUID,
  key Material,
  key Operationsrno,
  key Operationdescription,
  key Supplier,
  key CastingVendor,
  Price,
  BoringQuantity,
  UoM,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.lastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  Lastchangedat,
  _BaseEntity,
  _Head : redirected to parent ZC_OPERTNHEADER
}
