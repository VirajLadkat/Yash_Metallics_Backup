@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZGATEPRSN_TMG'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GATEPRSN_TMG
  provider contract transactional_query
  as projection on ZR_GATEPRSN_TMG
  association [1..1] to ZR_GATEPRSN_TMG as _BaseEntity on $projection.Plant = _BaseEntity.Plant and $projection.Gatepersonname = _BaseEntity.Gatepersonname
{
@Consumption.valueHelpDefinition: [{ entity:{ name: 'I_PlantSTDVH', element: 'Plant' }}]
  key Plant,
  key Gatepersonname,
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
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity
}
