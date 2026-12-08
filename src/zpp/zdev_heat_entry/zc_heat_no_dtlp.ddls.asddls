@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZHEAT_NO_DTLP'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_HEAT_NO_DTLP
  provider contract transactional_query
  as projection on ZR_HEAT_NO_DTLP
  association [1..1] to ZR_HEAT_NO_DTLP as _BaseEntity on $projection.UUID = _BaseEntity.UUID
{
  key UUID,
  Heatno1,
  Date1,
  Plant1,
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
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  Productionorderno1,
  Material1,
  Materialdesc1,
  Heatqty1,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  Units1,
  Noofheat1,
  User1,
  Time1,
  Serialno1,
  Heatunitconsumption1,
  Shift1,
  Storagelocation,
  Isheatnoconfirmed,
  Furnace,
  ShiftCode,
  Temprature1,
  Temprature2,
  Temprature3,
  Temprature4,
  CupTemp,
  CEReading,
  CReading,
  SiReading,
  ShortQuantity,
  BoxWeight,
  CastingWeight,
  Cavity,
  _BaseEntity,
  _childd : redirected to composition child ZC_HEAT_NO_CHDP1
}
