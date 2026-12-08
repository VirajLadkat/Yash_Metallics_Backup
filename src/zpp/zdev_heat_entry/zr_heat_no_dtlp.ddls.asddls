//@AccessControl.authorizationCheck: #MANDATORY
//@Metadata.allowExtensions: true
//@ObjectModel.sapObjectNodeType.name: 'ZHEAT_NO_DTLP'
//@EndUserText.label: '###GENERATED Core Data Service Entity'
//define root view entity ZR_HEAT_NO_DTLP
//  as select from zdt_heat_no_dtlp
//  
//  composition[0..*] of ZR_HEAT_NO_CHDP as _childd
//{
//  key uuid as UUID,
//  heatno1 as Heatno1,
//  date1 as Date1,
//  plant1 as Plant1,
//  @Semantics.systemDateTime.createdAt: true
//  createdat as Createdat,
//  @Semantics.user.createdBy: true
//  createdby as Createdby,
//  @Semantics.user.localInstanceLastChangedBy: true
//  lastchangedby as Lastchangedby,
//  @Semantics.systemDateTime.localInstanceLastChangedAt: true
//  lastchangedat as Lastchangedat,
//  @Semantics.systemDateTime.localInstanceLastChangedAt: true
//  locallastchangedat as Locallastchangedat,
//  productionorderno1 as Productionorderno1,
//  material1 as Material1,
//  materialdesc1 as Materialdesc1,
//  heatqty1 as Heatqty1,
//  @Consumption.valueHelpDefinition: [ {
//    entity.name: 'I_UnitOfMeasureStdVH', 
//    entity.element: 'UnitOfMeasure', 
//    useForValidation: true
//  } ]
//  units1 as Units1,
//  noofheat1 as Noofheat1,
//  user1 as User1,
//  time1 as Time1,
//  serialno1 as Serialno1,
//  heatunitconsumption1 as Heatunitconsumption1,
//  shift1 as Shift1,
//  storagelocation as Storagelocation,
//  isheatnoconfirmed as Isheatnoconfirmed,
//  furnace as Furnace,
//  shiftcode as ShiftCode,
//  temprature1             as Temprature1,
//  temprature2             as Temprature2,
//  temprature3             as Temprature3,
//  temprature4             as Temprature4,
//  cuptemp                 as CupTemp,
//  cereading               as CEReading,
//  creading                as CReading,
//  sireading               as SiReading,
//  shortquantity           as ShortQuantity,
//    _childd
//}


@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZHEAT_NO_DTLP'
@EndUserText.label: 'Heat No Details'

define root view entity ZR_HEAT_NO_DTLP
  as select from zdt_heat_no_dtlp

  composition [0..*] of ZR_HEAT_NO_CHDP as _childd

{
  key uuid as UUID,

      heatno1 as Heatno1,
      date1 as Date1,
      plant1 as Plant1,

      @Semantics.systemDateTime.createdAt: true
      createdat as Createdat,

      @Semantics.user.createdBy: true
      createdby as Createdby,

      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby as Lastchangedby,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat as Lastchangedat,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchangedat as Locallastchangedat,

      productionorderno1 as Productionorderno1,
      material1 as Material1,
      materialdesc1 as Materialdesc1,
      heatqty1 as Heatqty1,

      @Consumption.valueHelpDefinition: [{
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      }]
      units1 as Units1,

      noofheat1 as Noofheat1,
      user1 as User1,
      time1 as Time1,
      serialno1 as Serialno1,
      heatunitconsumption1 as Heatunitconsumption1,
      shift1 as Shift1,
      storagelocation as Storagelocation,
      isheatnoconfirmed as Isheatnoconfirmed,
      furnace as Furnace,
      shiftcode as ShiftCode,
      temprature1 as Temprature1,
      temprature2 as Temprature2,
      temprature3 as Temprature3,
      temprature4 as Temprature4,
      cuptemp as CupTemp,
      cereading as CEReading,
      creading as CReading,
      sireading as SiReading,
      shortquantity as ShortQuantity,
      
      boxweight    as BoxWeight,
      castingweight         as CastingWeight,
      cavity               as Cavity,

      _childd
}

