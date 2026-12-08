@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Billing Documents'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_BillingDocuments
  as select from    I_BillingDocument          as a

    left outer join I_BillingDocumentItem      as _Item              on a.BillingDocument = _Item.BillingDocument
  //    and _Item.BillingDocumentItem = '000010'

    left outer join I_BusinessPartner          as _BillToName        on _Item.BillToParty = _BillToName.BusinessPartner

    left outer join I_BusinessPartner          as TransporterName    on a.YY1_DomesticTrans_BDH = TransporterName.BusinessPartner

    left outer join I_BusinessPartner          as ShipToPartyDetails on _Item.ShipToParty = ShipToPartyDetails.BusinessPartner


    left outer join ZI_Address                 as BillToAddress      on  BillToAddress.BusinessPartner = _Item.BillToParty
                                                                     and BillToAddress.Customer        = _Item.BillToParty


    left outer join ZI_Address                 as ShipToAddress      on  ShipToAddress.BusinessPartner = _Item.ShipToParty
                                                                     and ShipToAddress.Customer        = _Item.ShipToParty


    left outer join ZI_Address                 as SoldToAddress      on  SoldToAddress.BusinessPartner = a.SoldToParty
                                                                     and SoldToAddress.Customer        = a.SoldToParty

    left outer join I_Businesspartnertaxnumber as TransporterTax     on  TransporterName.BusinessPartner = TransporterTax.BusinessPartner
                                                                     and TransporterTax.BPTaxType        = 'IN3'

    left outer join I_Businesspartnertaxnumber as _BillToTax         on  _Item.BillToParty    = _BillToTax.BusinessPartner
                                                                     and _BillToTax.BPTaxType = 'IN3'

    left outer join I_Businesspartnertaxnumber as _BillToTax1        on  _Item.ShipToParty     = _BillToTax1.BusinessPartner
                                                                     and _BillToTax1.BPTaxType = 'IN3'

    left outer join I_Customer                 as _Customer          on _Customer.Customer = a.SoldToParty

    left outer join I_Customer                 as _DispatchAddr      on _Customer.Customer = _Item.ShipToParty

    left outer join I_Plant                    as _Plant             on _Item.Plant = _Plant.Plant

    left outer join I_OrganizationAddress      as _PlantAddr         on _Plant.AddressID = _PlantAddr.AddressID

    left outer join ZI_BillingDocPricingSum    as pricingSum         on pricingSum.BillingDocument = a.BillingDocument

    left outer join ZI_IRNEWAY_DETAILS         as irneway            on irneway.Invoice = a.BillingDocument

    left outer join ZI_SUBCONEWB_DETAILS       as SCEWB              on SCEWB.Invoice = a.BillingDocument

    left outer join I_CustomFieldCodeListText  as _PortText          on  _PortText.CustomFieldID = 'YY1_PORTOFLOADING'
                                                                     and _PortText.Code          = a.YY1_PortofLoading_BDH
                                                                     and _PortText.Language      = $session.system_language



  association [0..*] to ZI_InvoiceItemDetails as _InvoiceItemDetails on $projection.BillingDocument = _InvoiceItemDetails.BillingDocument

{
  key a.BillingDocument,
  key a.CompanyCode,

      a.SalesOrganization,
      a.BillingDocumentType,
      case
        when irneway.Ewaybillno is not null
            then max(irneway.VehicleNumber)
        when SCEWB.SCEWayBillNo is not null
            then max( SCEWB.VehicleNumber )
        else
            a.YY1_VechicleNo_BDH
      end                                                                        as VehicleNo,
      a.YY1_DomesticTrans_BDH,
      a.CreationDate,
      a.CreationTime,
      a.CreatedByUser,
      a.DocumentReferenceID,
      a.PlantSupplier,
      a.BillingDocumentType                                                      as BillingType,
      a.SoldToParty,
      a.BillingDocumentIsCancelled,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.TotalTaxAmount                                                           as TaxAmount,

      max(_Item.Plant)                                                           as Plant,

      max(_BillToName.BusinessPartnerFullName)                                   as CustomerName,

      _Item.TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.TotalNetAmount                                                           as NetAmount,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      (
        a.TotalNetAmount + a.TotalTaxAmount
      )                                                                          as TotalInvoiceAmount,

      a.DocumentReferenceID                                                      as IRN,

      case
        when irneway.Ewaybillno is null
            then max(TransporterName.BusinessPartnerFullName)
        else
            max(irneway.TransporterName)
      end                                                                        as TransporterName,

      case
        when irneway.Ewaybillno is null
            then max(TransporterTax.BPTaxNumber)
        else
            max(irneway.TransporterGSTIN)
      end                                                                        as TransporterGSTIN,

      a.DistributionChannel,
      a.BillingDocumentDate,



      max(_PlantAddr.AddresseeName1)                                             as sellerLegalName,
      max(_PlantAddr.StreetName)                                                 as sellerPlantStreetName,
      max(_PlantAddr.StreetPrefixName1)                                          as sellerPlantAddr,
      max(_PlantAddr.StreetPrefixName2)                                          as sellerPlantAddr2,
      max(_PlantAddr.StreetSuffixName1)                                          as sellerPlantAddrSuff1,
      max(_PlantAddr.StreetSuffixName2)                                          as sellerPlantAddrSuff2,
      max(_PlantAddr.CityName)                                                   as sellerPlantCityName,
      max(_PlantAddr.PostalCode)                                                 as sellerPlantPostalCode,
      max(_PlantAddr.Region)                                                     as sellerPlantRegionState,



      a.SoldToParty                                                              as buyerLegalName,

      max(_BillToTax.BPTaxNumber)                                                as buyerGSTIN,

      max(BillToAddress.CityName)                                                as buyerCityName,

      max(BillToAddress.StreetName)                                              as buyerStreetName,

      max(BillToAddress.PostalCode)                                              as buyerPostalCode,

      max(BillToAddress.Country)                                                 as BillToPartyCountry,

      max(BillToAddress.DistrictName)                                            as buyerDistrictName,

      max(BillToAddress.StreetPrefixName1)                                       as buyerStreetName2,

      max(BillToAddress.StreetPrefixName2)                                       as buyerStreetName3,

      max(BillToAddress.StreetSuffixName1)                                       as buyerStreetSufffixName1,

      max(BillToAddress.StreetSuffixName2)                                       as buyerStreetSufffixName2,

      max(BillToAddress.Region)                                                  as buyerRegion,

      max(BillToAddress.HouseNumber)                                             as buyerHouseNumber,

      max(BillToAddress.OrganizationName1)                                       as buyerOrganizationName1,

      max(BillToAddress.OrganizationName2)                                       as buyerOrganizationName2,

      max(BillToAddress.OrganizationName3)                                       as buyerOrganizationName3,

      max(BillToAddress.OrganizationName4)                                       as buyerOrganizationName4,

      max(BillToAddress.EmailAddress)                                            as buyerEmailAddress,

      max(BillToAddress.AddressSearchTerm2)                                      as buyerPlantCode,



      max(_Item.ShipToParty)                                                     as shipdetailsName,

      max(_BillToTax1.BPTaxNumber)                                               as shippigGSTIN,

      max(ShipToPartyDetails.BusinessPartnerFullName)                            as shipDetailsLegalName,

      max(ShipToAddress.CityName)                                                as ShipDtlsCityName,

      max(ShipToAddress.StreetName)                                              as ShipDtlsAddress1,

      max(ShipToAddress.PostalCode)                                              as ShipDtlsPostalCode,

      max(ShipToAddress.DistrictName)                                            as ShipDtlsDistrictName,

      max(ShipToAddress.StreetPrefixName1)                                       as ShipDtlsAddress2,

      max(ShipToAddress.StreetPrefixName2)                                       as ShipDtlsAddress3,

      max(ShipToAddress.StreetSuffixName1)                                       as ShipStreetSuffixName1,

      max(ShipToAddress.StreetSuffixName2)                                       as ShipStreetSuffixName2,

      max(ShipToAddress.Region)                                                  as ShipDtlsRegion,

      max(ShipToAddress.Country)                                                 as ShipDtlsCountry,

      max(ShipToAddress.HouseNumber)                                             as ShipDtlsHouseNumber,

      max(ShipToAddress.OrganizationName1)                                       as ShipDtlsOrganizationName1,

      max(ShipToAddress.OrganizationName2)                                       as ShipDtlsOrganizationName2,

      max(ShipToAddress.OrganizationName3)                                       as ShipDtlsOrganizationName3,

      max(ShipToAddress.OrganizationName4)                                       as ShipDtlsOrganizationName4,

      max(ShipToAddress.EmailAddress)                                            as ShipDtlsEmailAddress,

      max(ShipToAddress.AddressSearchTerm2)                                      as ShipDtlsPlantCode,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.TotalNetAmount                                                           as AssesibleAmount,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      pricingSum.CGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      pricingSum.SGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      pricingSum.IGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      ( a.TotalNetAmount + pricingSum.CGST + pricingSum.SGST + pricingSum.IGST ) as TotalInvoiceValue,

      a.AccountingExchangeRate,

      a.YY1_PortofDischarge_BDH,
      a.YY1_ExportType_BDH,
      a.YY1_PortofLoading_BDH                                                    as PortCode,
      _PortText.Description                                                      as PortDescription,


      max( irneway.Irn )                                                         as IRN_No,
      max( irneway.Ackno )                                                       as AckNo,
      max( irneway.AckDate )                                                     as AckDate,
      max( irneway.AckTime )                                                     as AckTime,
      max( irneway.CancelCode )                                                  as IRNCancelCode,
      max( irneway.CancelledDate )                                               as IRNCancelDate,
      max( irneway.CancelledTime )                                               as IRNCancelTime,
      max( irneway.CancelRemark )                                                as IRNCancelRemark,
      max( irneway.Ewaybillno  )                                                 as EWayBillNo,
      max( irneway.EwayBillDate )                                                as EwayBillDate,
      max( irneway.EwayBillTime )                                                as EwayBillTime,
      max( irneway.Ewaybillvalidtilldate )                                       as Ewaybillvalidtilldate,
      max( irneway.Ewaybillvalidtilltime )                                       as Ewaybillvalidtilltime,
      max( irneway.ModeOfTransport )                                             as ModeOfTransport,
      max( irneway.VehicleType )                                                 as VehicleType,
      max( irneway.Distance )                                                    as Distance,
      max( irneway.TransportDocumentNumber )                                     as TransportDocumentNumber,
      max( irneway.TransportDocumentDate )                                       as TransportDocumentDate,
      max( irneway.EWBCancelCode )                                               as EWBCancelCode,
      max( irneway.EWBCancelDate )                                               as EWBCancelDate,
      max( irneway.EWBCancelTime )                                               as EWBCancelTime,
      max( irneway.EWBCancelRemark )                                             as EWBCancelRemark,


      max( SCEWB.SCEWayBillNo )                                                  as SCEWayBillNo,
      max( SCEWB.SCEWBDate )                                                     as SCEWBDate,
      max( SCEWB.SCEWBTime )                                                     as SCEWBTime,
      max( SCEWB.SCEWBValidDate )                                                as SCEWBValidDate,
      max( SCEWB.SCEWBValidTime )                                                as SCEWBValidTime,
      max( SCEWB.SCVehicleType )                                                 as SCVehicleType,
      max( SCEWB.SCDistance )                                                    as SCDistance,
      max( SCEWB.SCTransDocDate )                                                as SCTransDocDate,
      max( SCEWB.SCTransDocNum )                                                 as SCTransDocNum,
      max( SCEWB.SCModeOfTransport )                                             as SCModeOfTransport,
      max( SCEWB.SCEWBCancelCode )                                               as SCEWBCancelCode,
      max( SCEWB.SCEWBCancelRemark )                                             as SCEWBCancelRemark,
      max( SCEWB.SCEWBCancelDate )                                               as SCEWBCancelDate,
      max( SCEWB.SCEWBCancelTime )                                               as SCEWBCancelTime,

      _InvoiceItemDetails
}

group by
  a.BillingDocument,
  a.CompanyCode,
  a.SalesOrganization,
  a.BillingDocumentType,
  a.YY1_VechicleNo_BDH,
  a.YY1_DomesticTrans_BDH,
  a.CreationDate,
  a.CreationTime,
  a.CreatedByUser,
  a.DocumentReferenceID,
  a.PlantSupplier,
  a.SoldToParty,
  a.BillingDocumentIsCancelled,
  a.TotalTaxAmount,
  a.TotalNetAmount,
  a.DistributionChannel,
  a.BillingDocumentDate,
  a.AccountingExchangeRate,
  _Item.TransactionCurrency,
  a.YY1_PortofDischarge_BDH,
  a.YY1_ExportType_BDH,
  a.YY1_PortofLoading_BDH,
  pricingSum.CGST,
  pricingSum.SGST,
  pricingSum.IGST,
  _PortText.Description,

  irneway.Ewaybillno,
  SCEWB.SCEWayBillNo
