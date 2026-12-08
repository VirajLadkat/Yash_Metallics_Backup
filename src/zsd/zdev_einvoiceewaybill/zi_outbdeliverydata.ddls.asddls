@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Outbound delivery data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OutbDeliveryData
  as select from    I_OutboundDelivery         as a

    left outer join I_DeliveryDocument         as _DeliveryDoc    on _DeliveryDoc.DeliveryDocument = a.OutboundDelivery

    left outer join I_BusinessPartner          as _BillToName     on a.SoldToParty = _BillToName.BusinessPartner

    left outer join I_BusinessPartner          as _ShipToName     on a.ShipToParty = _ShipToName.BusinessPartner

    left outer join I_BusinessPartner          as TransporterName on _DeliveryDoc.YY1_DomesticTrans_DLH = TransporterName.BusinessPartner

    left outer join I_Businesspartnertaxnumber as TransporterTax  on  TransporterName.BusinessPartner = TransporterTax.BusinessPartner
                                                                  and TransporterTax.BPTaxType        = 'IN3'

    left outer join I_Businesspartnertaxnumber as ShippingTax     on  TransporterName.BusinessPartner = ShippingTax.BusinessPartner
                                                                  and ShippingTax.BPTaxType           = 'IN3'

    left outer join ZI_OUTBDELIVERYITEM_SUM    as amt             on amt.OutboundDelivery = a.OutboundDelivery

    left outer join I_OrganizationAddress      as plt             on plt.AddressID = amt.AddressID

    left outer join ZI_Address                 as ShipToAddress   on  ShipToAddress.BusinessPartner = a.ShipToParty
                                                                  and ShipToAddress.Customer        = a.ShipToParty

    left outer join ZI_SUBCONEWB_DETAILS       as ewbDetails      on ewbDetails.Invoice = a.OutboundDelivery

  association [0..*] to ZI_OUTBDELIVERYITEM_DATA as _obdItem on _obdItem.OutboundDelivery = a.OutboundDelivery
{
  key a.OutboundDelivery,
      a.CreationDate,
      a.CreationTime,
      a.CreatedByUser,
      amt.CompanyCode,
      amt.Plant,
      amt.AddressID,
      a.SalesOrganization,
      a.DeliveryDocumentType,
      a.SoldToParty,
      _BillToName.BusinessPartnerFullName as CustomerName,

      case
        when ewbDetails.VehicleNumber is not initial
            then ewbDetails.VehicleNumber
        else
            _DeliveryDoc.YY1_VechicleNo_DLH
      end                                 as VehicleNo,

      case
        when ewbDetails.SCTransporterGSTIN is not initial
            then ewbDetails.SCTransporterGSTIN
        else TransporterTax.BPTaxNumber
      end                                 as TransporterGSTIN,

      case
        when ewbDetails.SCTransporterName is not initial
            then ewbDetails.SCTransporterName
        else
            TransporterName.BusinessPartnerFullName
      end                                 as TransporterName,

      amt.TotalItemPrice,
      amt.TotalCGSTAmount,
      amt.TotalSGSTAmount,
      amt.TotalIGSTAmount,
      ( amt.TotalItemPrice +
        amt.TotalCGSTAmount +
        amt.TotalSGSTAmount +
        amt.TotalIGSTAmount
        )                                 as TotalAmount,

      amt.TaxRate,

      plt.AddresseeName1                  as sellerLegalName,
      plt.StreetName                      as sellerPlantStreetName,
      plt.StreetPrefixName1               as sellerPlantAddr,
      plt.StreetPrefixName2               as sellerPlantAddr2,
      plt.StreetSuffixName1               as sellerPlantAddrSuff1,
      plt.StreetSuffixName2               as sellerPlantAddrSuff2,
      plt.CityName                        as sellerPlantCityName,
      plt.PostalCode                      as sellerPlantPostalCode,
      plt.Region                          as sellerPlantRegionState,

      a.ShipToParty,
      _ShipToName.BusinessPartnerFullName as ShipToName,
      ShippingTax.BPTaxNumber             as ShippingGSTIN,
      ShipToAddress.CityName,
      ShipToAddress.StreetName,
      ShipToAddress.PostalCode,
      ShipToAddress.DistrictName,
      ShipToAddress.StreetPrefixName1,
      ShipToAddress.StreetPrefixName2,
      ShipToAddress.StreetSuffixName1,
      ShipToAddress.StreetSuffixName2,
      ShipToAddress.Region,
      ShipToAddress.Country,
      ShipToAddress.HouseNumber,
      ShipToAddress.OrganizationName1,
      ShipToAddress.OrganizationName2,
      ShipToAddress.OrganizationName3,
      ShipToAddress.OrganizationName4,
      ShipToAddress.EmailAddress,
      ShipToAddress.AddressSearchTerm2,

      ewbDetails.SCEWayBillNo             as EwayBillNo,
      ewbDetails.SCEWBDate                as EwayBillCreationDate,
      ewbDetails.SCEWBTime                as EwayBillCreationTime,
      ewbDetails.SCEWBValidDate           as EwayBillValidDate,
      ewbDetails.SCEWBValidTime           as EwayBillValidTime,
      ewbDetails.SCEWBCancelCode          as EwayBillCancelCode,
      ewbDetails.SCEWBCancelRemark        as EwayBillCancelRemark,
      ewbDetails.SCEWBCancelDate          as EwayBillCancelDate,
      ewbDetails.SCModeOfTransport        as ModeOfTransport,
      ewbDetails.SCVehicleType            as VehicleType,
      ewbDetails.SCDistance               as Distance,
      ewbDetails.SCTransDocNum            as TransportDocumentNumber,
      ewbDetails.SCTransDocDate           as TransportDocumentDate,

      _obdItem
}
where
  (
       a.DeliveryDocumentType = 'LO'
    or a.DeliveryDocumentType = 'NL'
  )
