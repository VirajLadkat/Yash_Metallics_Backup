@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZPURCH_OP_I'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_PURCH_OP_I

  as projection on ZR_PURCH_OP_I
  association [1..1] to ZR_PURCH_OP_I as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Pono = _BaseEntity.Pono and $projection.Polineitem = _BaseEntity.Polineitem and $projection.Operationsrno = _BaseEntity.Operationsrno and $projection.Operation = _BaseEntity.Operation
{
  key UUID,
  key Pono,
  key Polineitem,
  key Operationsrno,
  key Operation,
   @EndUserText.label: 'Material'
    Material,
  Operationrate,
  Castingvendor,
  Boringweight,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  UOM,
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
  _Head : redirected to parent ZC_PURCH_OP_H
}
