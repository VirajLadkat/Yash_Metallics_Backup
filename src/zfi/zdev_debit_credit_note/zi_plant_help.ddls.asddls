@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Plant Help'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PLANT_Help
  as select from I_Plant
{
  key Plant     as Plant,
      PlantName as PlantName,
      Language  as Language
}
