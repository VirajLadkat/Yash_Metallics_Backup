@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTDISPMEMO_ITM'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_DISPMEMO_ITM
  as projection on ZR_DISPMEMO_ITM
  association [1..1] to ZR_DISPMEMO_ITM as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.ItmUUID = _BaseEntity.ItmUUID
{
  key UUID,
  key ItmUUID,
  ItemNo,
  Material,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  UOM,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  @Semantics: {
    quantity.unitOfMeasure: 'UOM'
  }
  Stock,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  @Semantics: {
    quantity.unitOfMeasure: 'UOM'
  }
  IssuedQty,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  _BaseEntity,
  _header  : redirected to parent ZC_DISPMEMO_CBO,
  _process : redirected to composition child ZC_DISPMEMO_PRC
}
