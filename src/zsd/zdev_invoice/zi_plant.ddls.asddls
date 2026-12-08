@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SD Plant Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_Plant as select from I_Plant as plant

left outer join I_OrgAddressDefaultRprstn as orgaddress on orgaddress.AddressID = plant.AddressID

{
    key plant.Plant,
    plant.PlantName,
    plant._ValuationArea.CompanyCode,
    
    orgaddress.AddresseeFullName,
    orgaddress.StreetName,
    orgaddress.StreetPrefixName1,
    orgaddress.StreetPrefixName2,
    orgaddress.StreetSuffixName1,
    orgaddress.StreetSuffixName2,
    orgaddress.PostalCode,
    orgaddress.CityName,
    orgaddress.DistrictName,
    orgaddress.Country,
    orgaddress.Region
    
    
}
