@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_SA_SUPPLIER_PAYMENT CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SA_SUPPLIER_PAYMENT
  as select from I_Supplier as sup
  association [0..1] to I_Address_2          as adr  on  adr.AddressID = sup.AddressID
  association [0..1] to I_BuPaIdentification as bpid on  bpid.BPIdentificationType = 'MSME'
                                                     and bpid.BusinessPartner      = sup.Supplier

{
  key sup.Supplier,
      sup.SupplierName,
      sup.SupplierFullName,
      sup.TaxNumber3,
      sup.Region,
      sup.CityName,
      sup.PostalCode,
      sup.StreetName,
      sup.Country,
      sup.PhoneNumber1,
      sup.BusinessPartnerPanNumber,
      sup._EmailAddress.EmailAddress,
      sup.AddressID,
      adr.StreetPrefixName1,
      adr.StreetPrefixName2,
      adr.StreetSuffixName1,
      adr.StreetSuffixName2,
      bpid.BPIdentificationNumber,
      adr.DistrictName,
      adr.HouseNumber,
      adr.Building
}
