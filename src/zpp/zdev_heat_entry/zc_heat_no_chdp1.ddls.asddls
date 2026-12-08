@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTHEAT_NO_CHDP'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_HEAT_NO_CHDP1
  as projection on ZR_HEAT_NO_CHDP
  association [1..1] to ZR_HEAT_NO_CHDP as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Cuuid = _BaseEntity.Cuuid
{
  key UUID,
  key Cuuid,
  Serialno1,
  Chargemixcomponent1,
  Storagelocation,
  Cmixcompdesc1,
  Componentqty1,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  Componentunit1,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.lastChangedBy: true
  }
  LastChangedBy,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  _BaseEntity,
  _Head: redirected to parent ZC_HEAT_NO_DTLP
}
