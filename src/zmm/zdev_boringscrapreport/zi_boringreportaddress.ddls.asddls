@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Boring Scrap Report Address Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BoringReportAddress
  as select from    I_Supplier           as supplier

    left outer join I_Address_2          as address    on address.AddressID = supplier.AddressID

    left outer join I_BuPaIdentification as buspartner on buspartner.BusinessPartner = supplier.Supplier
//    and buspartner.BPIdentificationNumber = 'AADHAR'

    left outer join I_RegionText         as regiontext on  regiontext.Region  = supplier.Region
                                                       and regiontext.Country = supplier.Country
{
  key supplier.Supplier,
      supplier.SupplierName,
      supplier.SupplierFullName,
      supplier.TaxNumber3,
      supplier.Region,
      supplier.CityName,
      supplier.PostalCode,
      supplier.StreetName,
      supplier.Country,
      supplier.PhoneNumber1,
      supplier.BusinessPartnerPanNumber,
      supplier.AddressID as AddressID_1,
      supplier._AddressDefaultRepresentation.StreetPrefixName1,
      supplier._AddressDefaultRepresentation.StreetPrefixName2,
      supplier._AddressDefaultRepresentation.StreetSuffixName1,
      supplier._AddressDefaultRepresentation.StreetSuffixName2,
      supplier._AddressDefaultRepresentation.AddressID,
      supplier._AddressDefaultRepresentation.AddressPersonID,
      supplier._AddressDefaultRepresentation.AddressRepresentationCode,
      supplier._AddressDefaultRepresentation._EmailAddress.EmailAddress,

      address.DistrictName,
      address._PersonAddress.HouseNumber,
      address._PersonAddress.Building,
      address.Country    as Country_1,

      buspartner.BPIdentificationNumber,

      regiontext.RegionName
}
