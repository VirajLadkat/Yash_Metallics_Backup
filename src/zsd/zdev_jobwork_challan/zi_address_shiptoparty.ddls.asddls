@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Address'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ADDRESS_ShipToParty 
as select from    I_BusinessPartner         as buspartner

    left outer join I_BusinessPartnerCustomer as buspartnercust on buspartner.BusinessPartner = buspartnercust.BusinessPartner

    left outer join I_Address_2               as address        on address.AddressID = buspartnercust.AddressID
    
    left outer join I_Businesspartnertaxnumber as buspartnertaxno on buspartnertaxno.BusinessPartner = buspartnercust.BusinessPartner
{
  key buspartnercust.Customer,
  key buspartner.BusinessPartner,
      //    buspartnercust._BusinessPartner,

      buspartner.BusinessPartnerFullName,

      address.CityName,
      address.DistrictName,
      address.PostalCode,
      address.StreetName,
      address.StreetPrefixName1,
      address.StreetPrefixName2,
      address.StreetSuffixName1,
      address.StreetSuffixName2,
      address.Region,
      address.Country,
      address.AddressID,
      address.OrganizationName1,
      address.OrganizationName2,
      address.OrganizationName3,
      address.OrganizationName4,
      address.HouseNumber,
      address.CorrespondenceLanguage,
      address._EmailAddress.EmailAddress,
      address.AddressSearchTerm2,
      
      buspartnertaxno.BPTaxNumber

}
