@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'View Entity for Plant Help'
}
define view entity ZC_PLANT_HELP
  as select from ZI_PLANT_HELP
  association [1..1] to ZI_PLANT_HELP as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT
{
  @Endusertext: {
    Label: 'Plant', 
    Quickinfo: 'Plant'
  }
  key Plant,
  @Endusertext: {
    Label: 'Plant Name', 
    Quickinfo: 'Plant Name'
  }
  PlantName,
  @Endusertext: {
    Label: 'Language Key', 
    Quickinfo: 'Language Key'
  }
  Language,
  _BaseEntity
}
