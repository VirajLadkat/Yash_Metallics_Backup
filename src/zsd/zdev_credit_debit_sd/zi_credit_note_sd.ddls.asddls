@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_CREDIT_NOTE_SD cds data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CREDIT_NOTE_SD
  as select from    I_BillingDocumentItem as billdocitem

    left outer join I_BillingDocument     as billdoc     on billdoc.BillingDocument = billdocitem.BillingDocument

    left outer join ZI_Address            as billtoparty on  billtoparty.BusinessPartner = billdocitem.BillToParty
                                                         and billtoparty.Customer        = billdocitem.BillToParty

    left outer join ZI_Address            as shiptoparty on  shiptoparty.BusinessPartner = billdocitem.ShipToParty
                                                         and shiptoparty.Customer        = billdocitem.ShipToParty

    left outer join ZI_Address            as soldtoparty on  soldtoparty.BusinessPartner = billdocitem.SoldToParty
                                                         and soldtoparty.Customer        = billdocitem.SoldToParty

    left outer join I_ProductPlantIntlTrd as prodplant   on  prodplant.Plant   = billdocitem.Plant
                                                         and prodplant.Product = billdocitem.Product

    left outer join I_Product             as product     on product.Product = billdocitem.Product

    left outer join ZI_Calculation        as ppr0        on  ppr0.BillingDocument     = billdocitem.BillingDocument
                                                         and ppr0.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and ppr0.ConditionType       = 'PPR0'

    left outer join I_SalesDocument       as salesdoc    on salesdoc.SalesDocument = billdocitem.SalesDocument


    left outer join ZI_Calculation        as jocg        on  jocg.BillingDocument     = billdocitem.BillingDocument
                                                         and jocg.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and jocg.ConditionType       = 'JOCG'

    left outer join ZI_Calculation        as josg        on  josg.BillingDocument     = billdocitem.BillingDocument
                                                         and josg.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and josg.ConditionType       = 'JOSG'

    left outer join ZI_Calculation        as joig        on  joig.BillingDocument     = billdocitem.BillingDocument
                                                         and joig.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and joig.ConditionType       = 'JOIG'

    left outer join ZI_Calculation        as jtc2        on  jtc2.BillingDocument     = billdocitem.BillingDocument
                                                         and jtc2.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and jtc2.ConditionType       = 'JTC2'

    left outer join ZI_Calculation        as zpac        on  zpac.BillingDocument     = billdocitem.BillingDocument
                                                         and zpac.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and zpac.ConditionType       = 'ZPAC'

    left outer join ZI_Calculation        as zfrt        on  zfrt.BillingDocument     = billdocitem.BillingDocument
                                                         and zfrt.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                         and zfrt.ConditionType       = 'ZFRT'

    left outer join ZR_LOGO_INFO          as Logo        on  Logo.CompanyCode = billdocitem.CompanyCode
                                                         and Logo.Plant       = billdocitem.Plant
    left outer join I_Plant               as plt         on plt.Plant = billdocitem.Plant

    left outer join I_CustomerSalesArea   as salesarea   on  salesarea.Division            = billdocitem.Division
                                                         and salesarea.DistributionChannel = billdocitem.DistributionChannel
                                                         and salesarea.SalesOrganization   = billdocitem.SalesOrganization
                                                         and salesarea.Customer            = billdocitem.BillToParty
{
  key billdocitem.BillingDocument,
  key billdocitem.BillingDocumentItem,
      billdocitem.BillingDocumentItemText,
      billdocitem._BillToParty.TaxNumber3   as BillToPartyGSTIN,
      billdocitem._BillToParty.CustomerName as BillToPartyCustomerName,
      billdocitem._ShipToParty.TaxNumber3   as ShipToPartyGSTIN,
      billdocitem._ShipToParty.CustomerName as ShipToPartyCustomerName,
      billdocitem.CompanyCode               as CompanyCode_1,
      billdocitem.Plant,
      plt.PlantName,
      billdocitem.Product,
      billdocitem.BillingQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      billdocitem.BillingQuantity,
      billdocitem.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdocitem.NetAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdocitem.TaxAmount,

      billdoc.BillingDocumentDate,
      billdoc.YY1_Remark_BDH                as Remark,

      billtoparty.BusinessPartner           as BillToParty,
      billtoparty.BusinessPartnerFullName   as BillToPartyName,
      billtoparty.CityName                  as BillToPartyCityName,
      billtoparty.DistrictName              as BillToPartyDistrictName,
      billtoparty.PostalCode                as BillToPartyPostalCode,
      billtoparty.StreetName                as BillToPartyStreetName,
      billtoparty.StreetPrefixName1         as BillToPartyStreetPrefixName1,
      billtoparty.StreetPrefixName2         as BillToPartyStreetPrefixName2,
      billtoparty.StreetSuffixName1         as BillToPartyStreetSuffixName1,
      billtoparty.StreetSuffixName2         as BillToPartyStreetSuffixName2,
      billtoparty.Region                    as BillToPartyRegion,
      billtoparty.Country                   as BillToPartyCountry,
      billtoparty.HouseNumber               as BillToPartyHouseNumber,
      billtoparty.OrganizationName1         as BillToPartyOrganizationName1,
      billtoparty.OrganizationName2         as BillToPartyOrganizationName2,
      billtoparty.OrganizationName3         as BillToPartyOrganizationName3,
      billtoparty.OrganizationName4         as BillToPartyOrganizationName4,
      billtoparty.EmailAddress              as BillToPartyEmailAddress,
      billtoparty.AddressSearchTerm2        as BillToPartyPlantCode,


      shiptoparty.BusinessPartner           as ShipToParty,
      billtoparty.BusinessPartnerFullName   as ShipToPartyName,
      shiptoparty.CityName                  as ShipToPartyCityName,
      shiptoparty.DistrictName              as ShipToPartyDistrictName,
      shiptoparty.PostalCode                as ShipToPartyPostalCode,
      shiptoparty.StreetName                as ShipToPartyStreetName,
      shiptoparty.StreetPrefixName1         as ShipToPartyStreetPrefixName1,
      shiptoparty.StreetPrefixName2         as ShipToPartyStreetPrefixName2,
      shiptoparty.StreetSuffixName1         as ShipToPartyStreetSuffixName1,
      shiptoparty.StreetSuffixName2         as ShipToPartyStreetSuffixName2,
      shiptoparty.Region                    as ShipToPartyRegion,
      shiptoparty.Country                   as ShipToPartyCountry,
      shiptoparty.HouseNumber               as ShipToPartyHouseNumber,
      shiptoparty.OrganizationName1         as ShipToPartyOrganizationName1,
      shiptoparty.OrganizationName2         as ShipToPartyOrganizationName2,
      shiptoparty.OrganizationName3         as ShipToPartyOrganizationName3,
      shiptoparty.OrganizationName4         as ShipToPartyOrganizationName4,
      shiptoparty.EmailAddress              as ShipToPartyEmailAddress,
      shiptoparty.AddressSearchTerm2        as ShipToPartyPlantCode,


      soldtoparty.Customer                  as SoldToParty,
      billtoparty.BusinessPartnerFullName   as SoldToPartyName,
      soldtoparty.CityName                  as SoldToPartyCityName,
      soldtoparty.DistrictName              as SoldToPartyDistrictName,
      soldtoparty.PostalCode                as SoldToPartyPostalCode,
      soldtoparty.StreetName                as SoldToPartyStreetName,
      soldtoparty.StreetPrefixName1         as SoldToPartyStreetPrefixName1,
      soldtoparty.StreetPrefixName2         as SoldToPartyStreetPrefixName2,
      soldtoparty.StreetSuffixName1         as SoldToPartyStreetSuffixName1,
      soldtoparty.StreetSuffixName2         as SoldToPartyStreetSuffixName2,
      soldtoparty.Region                    as SoldToPartyRegion,
      soldtoparty.Country                   as SoldToPartyCountry,
      soldtoparty.HouseNumber               as SoldToPartyyHouseNumber,
      soldtoparty.OrganizationName1         as SoldToPartyOrganizationName1,
      soldtoparty.OrganizationName2         as SoldToPartyOrganizationName2,
      soldtoparty.OrganizationName3         as SoldToPartyOrganizationName3,
      soldtoparty.OrganizationName4         as SoldToPartyOrganizationName4,
      soldtoparty.AddressSearchTerm2        as SoldToPartyPlantCode,


      prodplant.ConsumptionTaxCtrlCode,

      ppr0.ConditionCurrency,
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      ppr0.ConditionAmount                  as PPR0Amount,
      ppr0.ConditionRateAmount              as PPR0Rate,
      cast(
        (cast( ppr0.ConditionRateAmount as abap.dec( 15, 2 ) )
          * cast( billdocitem.BillingQuantity as abap.dec( 15, 2 ) ))
        as abap.dec( 15, 2 ) )              as ValueAmount,

      salesdoc.PurchaseOrderByCustomer,
      salesdoc.CustomerPurchaseOrderDate,

      jocg.ConditionRateValue               as JOCGRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      jocg.ConditionAmount                  as JOCGAmount,


      josg.ConditionRateValue               as JOSGRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      josg.ConditionAmount                  as JOSGAmount,


      joig.ConditionRateValue               as JOIGRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      joig.ConditionAmount                  as JOIGAmount,


      jtc2.ConditionRateValue               as JTC2Rate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      jtc2.ConditionAmount                  as JTC2Amount,


      zpac.ConditionRateValue               as ZPACRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zpac.ConditionAmount                  as ZPACAmount,


      zfrt.ConditionRateValue               as ZFRTRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zfrt.ConditionAmount                  as ZFRTAmount,
      Logo.CompanyName,
      Logo.CompanyAddress,
      Logo.CompanyGstin,
      Logo.CompanyPan,
      Logo.CompanyEmail,
      Logo.LogoBase64,
      salesarea.AccountByCustomer



}
where
  billdocitem.BillingDocumentType = 'G2'
