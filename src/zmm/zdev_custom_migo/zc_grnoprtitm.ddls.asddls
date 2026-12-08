@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZGRNOPRTITM'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_GRNOPRTITM

  as projection on ZR_GRNOPRTITM
  association [1..1] to ZR_GRNOPRTITM as _BaseEntity on $projection.Plant = _BaseEntity.Plant and $projection.Supplier = _BaseEntity.Supplier and $projection.Postingdate = _BaseEntity.Postingdate and $projection.Purchaseorder = _BaseEntity.Purchaseorder and $projection.Material = _BaseEntity.Material and $projection.Polineitem = _BaseEntity.Polineitem and $projection.Operation = _BaseEntity.Operation
{
  key Plant,
  key Supplier,
  key Postingdate,
  key Purchaseorder,
  key Material,
  key Polineitem,
  key Operation,
  Boringweight,
  Boringqty,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  UOM,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  _BaseEntity,
   _Head : redirected to parent ZC_GRNOPRTNHDR
}
