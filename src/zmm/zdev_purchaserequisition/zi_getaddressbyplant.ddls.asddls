@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Fetch Standard Delivery Address by Plant ID'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.usageType:{
    serviceQuality: #A,
    sizeCategory: #S,
    dataClass: #MASTER
}
define view entity ZI_GetAddressByPlant
  as select from I_Plant as Plant
  
  /* Joins with modern Cloud-released Address Master view */
  association [0..1] to I_Address_2 as _PlantAddress on Plant.AddressID = _PlantAddress.AddressID
{
  key Plant.Plant,
      Plant.PlantName,
      Plant.AddressID,

      /* --- Plant Address Output Mapped to Your Structural Needs --- */
      _PlantAddress.OrganizationName1 as BusinessPartnerName1,
      _PlantAddress.StreetName        as StreetName,
      _PlantAddress.HouseNumber       as HouseNumber,
      _PlantAddress.PostalCode        as PostalCode,
      _PlantAddress.CityName          as CityName,
      _PlantAddress.Country           as Country,
      _PlantAddress.Region            as Region
}
