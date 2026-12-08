@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Valuated Material VH'
@Search.searchable: true
define view entity ZI_SD_ValMaterialVH
  as select from ZI_ServiceDeliveryData
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Valuated Material'
  key ValuatedMaterial
}
where ValuatedMaterial <> ''
group by ValuatedMaterial
