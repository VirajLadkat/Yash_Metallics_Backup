@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Plant Help'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PLANT_VH
  as select from I_Plant
  
{
  key Plant     as Plant,
      PlantName as PlantName,
      _ValuationArea.CompanyCode as CompanyCode,
     _ValuationArea._CompanyCode.CompanyCodeName as CompanyCodeName,
      Language  as Language
}
