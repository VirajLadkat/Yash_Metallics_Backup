@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Packing List Form Print'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PACKLIST_FORM
  as select from    I_BillingDocument     as Header

    left outer join I_BillingDocumentItem as item        on item.BillingDocument = Header.BillingDocument

    left outer join I_SalesDocument       as salesdoc    on salesdoc.SalesDocument = item.SalesDocument

    left outer join I_ProductPlantIntlTrd as prodplant   on  prodplant.Plant   = item.Plant
                                                         and prodplant.Product = item.Product

    left outer join ZR_LOGO_INFO          as logo        on logo.Plant = item.Plant

    left outer join ZI_ADDRESS_2          as billtoparty on  billtoparty.BusinessPartner = item.BillToParty
                                                         and billtoparty.Customer        = item.BillToParty

    left outer join ZI_ADDRESS_2          as shiptoparty on  shiptoparty.BusinessPartner = item.ShipToParty
                                                         and shiptoparty.Customer        = item.ShipToParty

    left outer join ZI_ADDRESS_2          as soldtoparty on  soldtoparty.BusinessPartner = item.SoldToParty
                                                         and soldtoparty.Customer        = item.SoldToParty

  association [0..1] to I_BusinessPartner as _BillToParty on $projection.BillToParty = _BillToParty.BusinessPartner

  association [0..1] to I_BusinessPartner as _ShipToParty on $projection.ShipToParty = _ShipToParty.BusinessPartner

  association [0..1] to I_BusinessPartner as _SoldToParty on $projection.SoldToParty = _SoldToParty.BusinessPartner



{
  key Header.BillingDocument                             as PackingListNo,
  key item.BillingDocumentItem                           as PackingListItem,
      Header.BillingDocumentDate                         as PackingListDate,
      Header.IncotermsClassification                     as Delivery,
      Header.CustomerPaymentTerms                        as Payment,
      Header.CompanyCode,

      item.SalesDocument                                 as SalesDocument,
      item.BillToParty                                   as BillToParty,
      item.ShipToParty                                   as ShipToParty,
      item.SoldToParty                                   as SoldToParty,
      item.Product                                       as DescriptionOfGoods,
      item.BillingDocumentItemText                      as NewDescriptionOfGoods,

      Header.YY1_DomesticTrans_BDH                       as Transporter,
      Header._YY1_DomesticTrans_BDH.BusinessPartnerName1 as TransporterFullName,
      Header.YY1_Precarrageby_BDH                        as PreCarriageBy,
      Header.YY1_Placeofreceiptprec_BDH                  as PlaceOfReceiptByPreCarrier,
      Header.YY1_PortofLoading_BDH                       as PortOfLoading,
      Header.YY1_PortofDischarge_BDH                     as PortOfDischarge,
      Header.YY1_Finaldestination_BDH                    as FinalDestination,
      Header.YY1_Countryoforigin_BDH                     as CountryOfOriginOfGoods,
      Header.YY1_CountryofFinaldest_BDH                  as CountryOfFinalDestination,

      salesdoc.PurchaseOrderByCustomer                   as PoRefName,
      salesdoc.CustomerPurchaseOrderDate                 as PoRefDate,
      prodplant.ConsumptionTaxCtrlCode                   as HSNCODE,


      /* --- Invoice To (Bill-To) address --- */
      billtoparty.OrganizationName1                      as BillToOrganizationName1,
      billtoparty.OrganizationName2                      as BillToOrganizationName2,
      billtoparty.OrganizationName3                      as BillToOrganizationName3,
      billtoparty.HouseNumber                            as BillToHouseNumber,
      billtoparty.StreetName                             as BillToStreetName,
      billtoparty.StreetPrefixName1                      as BillToStreetPrefixName1,
      billtoparty.StreetPrefixName2                      as BillToStreetPrefixName2,
      billtoparty.StreetSuffixName1                      as BillToStreetSuffixName1,
      billtoparty.StreetSuffixName2                      as BillToStreetSuffixName2,
      billtoparty.Region                                 as BillToRegion,
      billtoparty.Country                                as BillToCountry,
      billtoparty.CityName                               as BillToCity,
      billtoparty.PostalCode                             as BillToPostalCode,

      /* --- Ship To address --- */
      shiptoparty.OrganizationName1                      as ShipToOrganizationName1,
      shiptoparty.OrganizationName2                      as ShipToOrganizationName2,
      shiptoparty.OrganizationName3                      as ShipToOrganizationName3,
      shiptoparty.HouseNumber                            as ShipToHouseNumber,
      shiptoparty.StreetName                             as ShipToStreetName,
      shiptoparty.StreetPrefixName1                      as ShipToStreetPrefixName1,
      shiptoparty.StreetPrefixName2                      as ShipToStreetPrefixName2,
      shiptoparty.StreetSuffixName1                      as ShipToStreetSuffixName1,
      shiptoparty.StreetSuffixName2                      as ShipToStreetSuffixName2,
      shiptoparty.Region                                 as ShipToRegion,
      shiptoparty.Country                                as ShipToCountry,
      shiptoparty.CityName                               as ShipToCity,
      shiptoparty.PostalCode                             as ShipToPostalCode,

      /* --- Sold To address --- */
      soldtoparty.OrganizationName1                      as SoldToOrganizationName1,
      soldtoparty.OrganizationName2                      as SoldToOrganizationName2,
      soldtoparty.OrganizationName3                      as SoldToOrganizationName3,
      soldtoparty.HouseNumber                            as SoldToHouseNumber,
      soldtoparty.StreetName                             as SoldToStreetName,
      soldtoparty.StreetPrefixName1                      as SoldToStreetPrefixName1,
      soldtoparty.StreetPrefixName2                      as SoldToStreetPrefixName2,
      soldtoparty.StreetSuffixName1                      as SoldToStreetSuffixName1,
      soldtoparty.StreetSuffixName2                      as SoldToStreetSuffixName2,
      soldtoparty.Region                                 as SoldToRegion,
      soldtoparty.Country                                as SoldToCountry,
      soldtoparty.CityName                               as SoldToCity,
      soldtoparty.PostalCode                             as SoldToPostalCode,

      case Header.CompanyCode
        when '1000' then 'IEC CODE- 3105009922'   // YASH
        when '2000' then 'IEC CODE- 3111017010'   // SAPRE AUTO ANCILLARIES
        else ''
      end                                                as ExportersRef,


      _BillToParty,
      _ShipToParty,
      _SoldToParty
}
