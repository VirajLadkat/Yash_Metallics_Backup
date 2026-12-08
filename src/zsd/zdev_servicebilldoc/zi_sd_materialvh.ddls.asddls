@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Non-Valuated Material VH'
@Search.searchable: true
define view entity ZI_SD_MaterialVH
  as select from ZI_ServiceDeliveryData
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Non-Valuated Material'
  key nonValuatedMaterial as Material
}
group by nonValuatedMaterial
