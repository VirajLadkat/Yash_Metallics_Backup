@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZOPERTNHEADER'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_OPERTNHEADER
  provider contract transactional_query
  as projection on ZR_OPERTNHEADER
  association [1..1] to ZR_OPERTNHEADER as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Material = _BaseEntity.Material and $projection.Supplier = _BaseEntity.Supplier  and $projection.CastingVendor = _BaseEntity.CastingVendor 
{
  key UUID,
  key Material,
  key Supplier,
  key CastingVendor,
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
  _Operations: redirected to composition child ZC_OPERTNITEM
}
