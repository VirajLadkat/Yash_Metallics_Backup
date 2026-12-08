@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Plant Address'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PlantAddress
  as select from I_Plant as Plant
    left outer join I_Address_2 as Address
      on Plant.AddressID = Address.AddressID
{
    key Plant.Plant,

        Plant.PlantName,

        Plant.AddressID,

        Address.StreetName,
        Address.HouseNumber,
        Address.PostalCode,
        Address.CityName,
        Address.Country,
        Address.Region,
        Address.DistrictName
}
