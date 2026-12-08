@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Supplier Address'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SUPPLIER_ADDRESS
  as select from I_Supplier as Supp

  association [0..1] to I_Address_2          as _add                on  _add.AddressID = Supp.AddressID

  association [0..1] to I_BuPaIdentification as _BuPaIdentification on  _BuPaIdentification.BusinessPartner = Supp.Supplier
                                                                       and _BuPaIdentification.BPIdentificationNumber = 'AADHAR'

  association [0..1] to I_RegionText         as _region             on  _region.Region  = Supp.Region
                                                                    and _region.Country = Supp.Country
{

  key Supp.Supplier,

      Supp.SupplierName,
      Supp.SupplierFullName,
      Supp.TaxNumber3,
      Supp.Region  as Region,
      Supp.CityName,
      Supp.PostalCode,
      Supp.StreetName,
      Supp.Country,
      Supp.PhoneNumber1,
      Supp.BusinessPartnerPanNumber,
      Supp.AddressID,
//      supp.AddressPersonID,
      Supp._AddressDefaultRepresentation.StreetPrefixName1,
      Supp._AddressDefaultRepresentation.StreetPrefixName2,
      Supp._AddressDefaultRepresentation.StreetSuffixName1,
      Supp._AddressDefaultRepresentation.StreetSuffixName2,
      //  supp._AddressDefaultRepresentation.AddressID,
      //  supp.AddressDefaultRepresentation.AddressPersonID,
      Supp._AddressDefaultRepresentation.AddressRepresentationCode,
      _BuPaIdentification.BPIdentificationNumber,
      Supp._EmailAddress.EmailAddress,
      //  supp.AddressDefaultRepresentation._AddressPersonName,
      Supp._AddressDefaultRepresentation._AddressRepresentationCode,
      _add.AddressPersonID,
      _add.DistrictName,
      _add._PersonAddress.HouseNumber,
      _add._PersonAddress.Building,
      _add.Country as RegionKey,
      _region.RegionName



}

