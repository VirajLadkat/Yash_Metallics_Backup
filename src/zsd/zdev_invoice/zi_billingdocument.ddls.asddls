@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SD Billing Document Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BillingDocument
  as select from    I_BillingDocumentItem     as billdocitem

    left outer join I_BillingDocument         as billdoc     on billdoc.BillingDocument = billdocitem.BillingDocument

    left outer join I_CompanyCodeStdVH        as companycode on companycode.CompanyCode = billdocitem.CompanyCode

    left outer join ZI_Address                as billtoparty on  billtoparty.BusinessPartner = billdocitem.BillToParty
                                                             and billtoparty.Customer        = billdocitem.BillToParty

    left outer join ZI_Address                as shiptoparty on  shiptoparty.BusinessPartner = billdocitem.ShipToParty
                                                             and shiptoparty.Customer        = billdocitem.ShipToParty

    left outer join ZI_Address                as soldtoparty on  soldtoparty.BusinessPartner = billdocitem.SoldToParty
                                                             and soldtoparty.Customer        = billdocitem.SoldToParty

    left outer join ZI_Plant                  as plant       on  plant.Plant       = billdocitem.Plant
                                                             and plant.CompanyCode = billdocitem.CompanyCode

    left outer join ZI_Calculation            as ppr0        on  ppr0.BillingDocument     = billdocitem.BillingDocument
                                                             and ppr0.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and ppr0.ConditionType       = 'PPR0'

    left outer join ZI_Calculation            as jocg        on  jocg.BillingDocument     = billdocitem.BillingDocument
                                                             and jocg.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and jocg.ConditionType       = 'JOCG'

    left outer join ZI_Calculation            as josg        on  josg.BillingDocument     = billdocitem.BillingDocument
                                                             and josg.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and josg.ConditionType       = 'JOSG'

    left outer join ZI_Calculation            as joig        on  joig.BillingDocument     = billdocitem.BillingDocument
                                                             and joig.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and joig.ConditionType       = 'JOIG'

    left outer join ZI_Calculation            as jtc2        on  jtc2.BillingDocument     = billdocitem.BillingDocument
                                                             and jtc2.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and jtc2.ConditionType       = 'JTC2'

    left outer join ZI_Calculation            as zpac        on  zpac.BillingDocument     = billdocitem.BillingDocument
                                                             and zpac.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and zpac.ConditionType       = 'ZPAC'

    left outer join ZI_Calculation            as zfrt        on  zfrt.BillingDocument     = billdocitem.BillingDocument
                                                             and zfrt.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and zfrt.ConditionType       = 'ZFRT'

    left outer join ZI_Calculation            as zama        on  zama.BillingDocument     = billdocitem.BillingDocument
                                                             and zama.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and zama.ConditionType       = 'ZAMA'

    left outer join ZI_Calculation            as zaml        on  zaml.BillingDocument     = billdocitem.BillingDocument
                                                             and zaml.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and zaml.ConditionType       = 'ZAML'

    left outer join ZI_Calculation            as zamp        on  zamp.BillingDocument     = billdocitem.BillingDocument
                                                             and zamp.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                             and zamp.ConditionType       = 'ZAMP'

    left outer join I_SalesDocument           as salesdoc    on salesdoc.SalesDocument = billdocitem.SalesDocument

    left outer join I_ProductPlantIntlTrd     as prodplant   on  prodplant.Plant   = billdocitem.Plant
                                                             and prodplant.Product = billdocitem.Product

    left outer join I_CustomerSalesArea       as salesarea   on  salesarea.Division            = billdocitem.Division
                                                             and salesarea.DistributionChannel = billdocitem.DistributionChannel
                                                             and salesarea.SalesOrganization   = billdocitem.SalesOrganization
                                                             and salesarea.Customer            = billdocitem.BillToParty

    left outer join I_Product                 as product     on product.Product = billdocitem.Product

    left outer join I_AE_CnsmpnTaxCtrlCodeTxt as hsntext     on hsntext.ConsumptionTaxCtrlCode = prodplant.ConsumptionTaxCtrlCode

    left outer join ZR_LOGO_INFO              as logo        on logo.Plant = billdocitem.Plant

    left outer join zdt_grr                   as grr         on grr.invoicenumber = billdocitem.BillingDocument

    left outer join zdt_asn                   as asn         on asn.invoicenumber = billdocitem.BillingDocument

  //    left outer join ZI_IRNEWAY_DETAILS        as ewaybill    on  ewaybill.Invoice       = billdocitem.BillingDocument
  //                                                             and ewaybill.EWBCancelDate is null
  //                                                             and ewaybill.CancelledDate is null

    left outer join ZI_EwbIRN_Details         as ewaybill    on ewaybill.Invoice = billdocitem.BillingDocument


    left outer join zdt_saveboxinv            as packing     on  packing.invoice = billdocitem.BillingDocument
                                                             and packing.item    = billdocitem.BillingDocumentItem

{
  key billdocitem.BillingDocument,
  key billdocitem.BillingDocumentItem,
      billdocitem.BillingDocumentItemText,
      billdocitem.BillingQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      billdocitem.BillingQuantity,
      billdocitem.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdocitem.NetAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdocitem.GrossAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdocitem.TaxAmount,
      billdocitem.DepartureCountry,
      billdocitem.ReferenceSDDocument,
      billdocitem.Plant,
      billdocitem.Product,
      billdocitem._ProductText.ProductName,
      billdocitem._BillToParty.TaxNumber3                 as BillToPartyGSTIN,
      billdocitem._BillToParty.CustomerName               as BillToPartyCustomerName,
      billdocitem._ShipToParty.TaxNumber3                 as ShipToPartyGSTIN,
      billdocitem._ShipToParty.CustomerName               as ShipToPartyCustomerName,
      billdocitem.CompanyCode                             as CompanyCode_1,
      //billdocitem.yy1_noofpackages_bdi,
      billdocitem._BillingDocument.CreatedByUser,
      billdocitem.ItemWeightUnit,
      @Semantics.quantity.unitOfMeasure: 'ItemWeightUnit'
      billdocitem.ItemNetWeight,
      @Semantics.quantity.unitOfMeasure: 'ItemWeightUnit'
      billdocitem.ItemGrossWeight,
      billdocitem._SalesDocumentItem.MaterialByCustomer,
      billdocitem.YY1_POSrNo_BDI,


      billdoc.SalesOrganization,
      billdoc.DistributionChannel,
      billdoc.Division,
      billdoc.BillingDocumentDate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdoc.TotalTaxAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billdoc.TotalNetAmount,
      billdoc.CustomerAccountAssignmentGroup,
      billdoc.FiscalYear,
      billdoc.CompanyCode,
      billdoc.CustomerGroup,
      billdoc.CityCode,
      billdoc.Region,
      billdoc.Country,
      billdoc.DocumentReferenceID,
      billdoc.County,
      billdoc.AccountingExchangeRate,
      billdoc.CreationDate,
      billdoc.CreationTime,
      billdoc.BillingDocument                             as BillingDocument_1,
      billdoc.BillingDocumentIsCancelled,
      billdoc.TransactionCurrency                         as TransactionCurrency_1,
      billdoc.ExchangeRateType,
      billdoc.BillingDocumentType,
      billdoc.AccountingPostingStatus,
      billdoc.YY1_VechicleNo_BDH                          as VehicleNumber,
      billdoc.YY1_DomesticTrans_BDH                       as TransporterName,
      billdoc._YY1_DomesticTrans_BDH.BusinessPartnerName1 as TransporterFullName,
      billdoc.YY1_ModeofDispatch_BDH                      as ModeOfTransport,
      billdoc.YY1_NoofBoxes_BDH                           as NoOfBoxes,
      billdoc.YY1_PackedIn_BDH                            as PackedIn,
      billdoc.YY1_Remark_BDH                              as Remark,
      billdoc.YY1_Precarrageby_BDH,
      billdoc.YY1_Placeofreceiptprec_BDH,
      billdoc.YY1_PortofLoading_BDH,
      billdoc.YY1_PortofDischarge_BDH,
      billdoc.YY1_Finaldestination_BDH,
      billdoc.YY1_Countryoforigin_BDH,
      billdoc.YY1_CountryofFinaldest_BDH,
      billdoc.YY1_LUTNo_BDH,


      companycode.CompanyCodeName,


      billtoparty.BusinessPartner                         as BillToParty,
      billtoparty.CityName                                as BillToPartyCityName,
      billtoparty.DistrictName                            as BillToPartyDistrictName,
      billtoparty.PostalCode                              as BillToPartyPostalCode,
      billtoparty.StreetName                              as BillToPartyStreetName,
      billtoparty.StreetPrefixName1                       as BillToPartyStreetPrefixName1,
      billtoparty.StreetPrefixName2                       as BillToPartyStreetPrefixName2,
      billtoparty.StreetSuffixName1                       as BillToPartyStreetSuffixName1,
      billtoparty.StreetSuffixName2                       as BillToPartyStreetSuffixName2,
      billtoparty.Region                                  as BillToPartyRegion,
      billtoparty.Country                                 as BillToPartyCountry,
      billtoparty.HouseNumber                             as BillToPartyHouseNumber,
      billtoparty.OrganizationName1                       as BillToPartyOrganizationName1,
      billtoparty.OrganizationName2                       as BillToPartyOrganizationName2,
      billtoparty.OrganizationName3                       as BillToPartyOrganizationName3,
      billtoparty.OrganizationName4                       as BillToPartyOrganizationName4,
      billtoparty.EmailAddress                            as BillToPartyEmailAddress,
      billtoparty.AddressSearchTerm2                      as BillToPartyPlantCode,


      shiptoparty.BusinessPartner                         as ShipToParty,
      shiptoparty.CityName                                as ShipToPartyCityName,
      shiptoparty.DistrictName                            as ShipToPartyDistrictName,
      shiptoparty.PostalCode                              as ShipToPartyPostalCode,
      shiptoparty.StreetName                              as ShipToPartyStreetName,
      shiptoparty.StreetPrefixName1                       as ShipToPartyStreetPrefixName1,
      shiptoparty.StreetPrefixName2                       as ShipToPartyStreetPrefixName2,
      shiptoparty.StreetSuffixName1                       as ShipToPartyStreetSuffixName1,
      shiptoparty.StreetSuffixName2                       as ShipToPartyStreetSuffixName2,
      shiptoparty.Region                                  as ShipToPartyRegion,
      shiptoparty.Country                                 as ShipToPartyCountry,
      shiptoparty.HouseNumber                             as ShipToPartyHouseNumber,
      shiptoparty.OrganizationName1                       as ShipToPartyOrganizationName1,
      shiptoparty.OrganizationName2                       as ShipToPartyOrganizationName2,
      shiptoparty.OrganizationName3                       as ShipToPartyOrganizationName3,
      shiptoparty.OrganizationName4                       as ShipToPartyOrganizationName4,
      shiptoparty.EmailAddress                            as ShipToPartyEmailAddress,
      shiptoparty.AddressSearchTerm2                      as ShipToPartyPlantCode,


      soldtoparty.Customer                                as SoldToParty,
      soldtoparty.CityName                                as SoldToPartyCityName,
      soldtoparty.DistrictName                            as SoldToPartyDistrictName,
      soldtoparty.PostalCode                              as SoldToPartyPostalCode,
      soldtoparty.StreetName                              as SoldToPartyStreetName,
      soldtoparty.StreetPrefixName1                       as SoldToPartyStreetPrefixName1,
      soldtoparty.StreetPrefixName2                       as SoldToPartyStreetPrefixName2,
      soldtoparty.StreetSuffixName1                       as SoldToPartyStreetSuffixName1,
      soldtoparty.StreetSuffixName2                       as SoldToPartyStreetSuffixName2,
      soldtoparty.Region                                  as SoldToPartyRegion,
      soldtoparty.Country                                 as SoldToPartyCountry,
      soldtoparty.HouseNumber                             as SoldToPartyyHouseNumber,
      soldtoparty.OrganizationName1                       as SoldToPartyOrganizationName1,
      soldtoparty.OrganizationName2                       as SoldToPartyOrganizationName2,
      soldtoparty.OrganizationName3                       as SoldToPartyOrganizationName3,
      soldtoparty.OrganizationName4                       as SoldToPartyOrganizationName4,
      soldtoparty.AddressSearchTerm2                      as SoldToPartyPlantCode,
      soldtoparty.BPTaxNumber,


      plant.PlantName,
      plant.AddresseeFullName                             as PlantAddresseeFullName,
      plant.StreetName                                    as PlantStreetName,
      plant.StreetPrefixName1                             as PlantStreetPrefixName1,
      plant.StreetPrefixName2                             as PlantStreetPrefixName2,
      plant.PostalCode                                    as PlantPostalCode,
      plant.CityName                                      as PlantCityName,
      plant.DistrictName                                  as PlantDistrictName,
      plant.Country                                       as PlantCountry,
      plant.Region                                        as PlantRegion,
      plant.CompanyCode                                   as PlantCompanyCode,


      ppr0.ConditionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      ppr0.ConditionAmount                                as PPR0Amount,
      ppr0.ConditionRateAmount                            as PPR0Rate,


      jocg.ConditionRateValue                             as JOCGRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      jocg.ConditionAmount                                as JOCGAmount,


      josg.ConditionRateValue                             as JOSGRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      josg.ConditionAmount                                as JOSGAmount,


      joig.ConditionRateValue                             as JOIGRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      joig.ConditionAmount                                as JOIGAmount,


      jtc2.ConditionRateValue                             as JTC2Rate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      jtc2.ConditionAmount                                as JTC2Amount,


      zpac.ConditionRateValue                             as ZPACRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zpac.ConditionAmount                                as ZPACAmount,


      zfrt.ConditionRateValue                             as ZFRTRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zfrt.ConditionAmount                                as ZFRTAmount,


      zama.ConditionRateValue                             as ZAMARate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zama.ConditionAmount                                as ZAMAAmount,


      zaml.ConditionRateValue                             as ZAMLRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zaml.ConditionAmount                                as ZAMLAmount,


      zamp.ConditionRateValue                             as ZAMPRate,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      zamp.ConditionAmount                                as ZAMPAmount,


      salesdoc.PurchaseOrderByCustomer,
      salesdoc.CustomerPurchaseOrderDate,
      salesdoc.IncotermsClassification,
      salesdoc.IncotermsLocation1,
      salesdoc.IncotermsLocation2,


      prodplant.ConsumptionTaxCtrlCode,

      hsntext.ConsumptionTaxCtrlCodeText1,
      hsntext.ConsumptionTaxCtrlCodeText2,

      salesarea.AccountByCustomer,
      salesarea.CustomerPaymentTerms,
      
      product.YY1_DrawingNoPartNo_PRD,

      logo.LogoBase64,
      logo.CompanyAddress,
      logo.CompanyName,
      logo.CompanyGstin,
      logo.CompanyEmail,

      asn.asnno                                           as ASNNumber,

      ewaybill.Ackno,
      ewaybill.AckDate,
      ewaybill.AckTime,
      ewaybill.Irn,
      ewaybill.Signedqrcode,
      ewaybill.Ewaybillno,
      ewaybill.EwayBillDate,
      ewaybill.Ewaybillvalidtilldate,
      ewaybill.EwayBillTime,
      ewaybill.Ewaybillvalidtilltime,
      ewaybill.EWBCancelDate,
      ewaybill.CancelledDate,


      packing.netweight,
      packing.grossweight
}

where
  billdocitem._BillingDocument.BillingDocumentIsCancelled != 'X'
//  and ewaybill.status                                         =  'S'
//  and ewaybill.actionname                                     =  'GENERATEIRN'
