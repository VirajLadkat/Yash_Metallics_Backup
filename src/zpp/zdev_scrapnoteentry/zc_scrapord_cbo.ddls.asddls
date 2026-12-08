@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZSCRAPORD_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SCRAPORD_CBO
  provider contract transactional_query
  as projection on ZR_SCRAPORD_CBO
  association [1..1] to ZR_SCRAPORD_CBO as _BaseEntity on $projection.Plant = _BaseEntity.Plant and $projection.OrderNo = _BaseEntity.OrderNo and $projection.Component = _BaseEntity.Component
{
  key Plant,
  key OrderNo,
  key Component,
  SapDescription,
  Date1,
  Material,
  HeaderMaterialDesc,
  OrderType,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  BaseUnit,
  @Semantics: {
    quantity.unitOfMeasure: 'BaseUnit'
  }
  TotalWeightInKg,
  Item,
  ComponentDescription,
  @Semantics: {
    quantity.unitOfMeasure: 'BaseUnit'
  }
  ComponentQuantity,
  StorageLocation,
  @Semantics: {
    quantity.unitOfMeasure: 'BaseUnit'
  }
  Weight,
  @Semantics: {
    quantity.unitOfMeasure: 'BaseUnit'
  }
  TotalWeight,
  @Semantics: {
    quantity.unitOfMeasure: 'BaseUnit'
  }
  SlipWeight,
  Remark,
  OrderConfirmed,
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
  @Semantics: {
    quantity.unitOfMeasure: 'BaseUnit'
  }
  AvailableStock,
  Batch,
  _BaseEntity
}
