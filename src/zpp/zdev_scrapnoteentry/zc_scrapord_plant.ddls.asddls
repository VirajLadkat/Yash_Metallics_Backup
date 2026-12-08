@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'DD for scrap order plant'
}
define view entity ZC_SCRAPORD_PLANT
  as select from ZI_SCRAPORD_PLANT
  association [1..1] to ZI_SCRAPORD_PLANT as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT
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
