@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Plant VH'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PACKLIST_PLANT_VH 
  as select from I_Plant         as Plant
    inner join   I_ValuationArea as ValArea on ValArea.ValuationArea = Plant.ValuationArea
{
      @Search.defaultSearchElement: true
  key Plant.Plant,
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      Plant.PlantName,
      ValArea.CompanyCode
}
