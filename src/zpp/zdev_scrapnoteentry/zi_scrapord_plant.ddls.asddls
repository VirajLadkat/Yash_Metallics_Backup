@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DD for scrap order plant'
@Metadata.ignorePropagatedAnnotations: true

define view  entity ZI_SCRAPORD_PLANT
  as select from I_Plant
{
    key Plant      as Plant,
        PlantName  as PlantName,
        Language   as Language
}
