@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTDISPMEMO_PRC'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_DISPMEMO_PRC
  as projection on ZR_DISPMEMO_PRC
  association [1..1] to ZR_DISPMEMO_PRC as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.ItmUUID = _BaseEntity.ItmUUID and $projection.PrcUUID = _BaseEntity.PrcUUID
{
  key UUID,
  key ItmUUID,
  key PrcUUID,
  ProcessType,
  Contractor,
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
  Qty,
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
  _Item   : redirected to parent ZC_DISPMEMO_ITM,
  _Header : redirected to ZC_DISPMEMO_CBO
}
