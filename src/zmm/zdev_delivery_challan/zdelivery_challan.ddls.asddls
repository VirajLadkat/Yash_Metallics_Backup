@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Delivery Challan'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZDELIVERY_CHALLAN
  as select from    I_BillingDocumentItem as bitem

    left outer join I_Supplier            as Supplier on Supplier.Supplier = bitem.PayerParty

    left outer join I_Address_2           as Address  on Address.AddressID = Supplier.AddressID

    left outer join ZR_LOGO_INFO          as details  on  bitem.Plant       = details.Plant
                                                      and bitem.CompanyCode = details.CompanyCode

    left outer join ZI_SUBCONEWB_DETAILS  as eway     on  eway.Invoice         = bitem.BillingDocument
                                                      and eway.SCEWBCancelCode is null

  association [0..1] to I_BillingDocument   as _BillingDocument on  $projection.BillingDocument = _BillingDocument.BillingDocument

  association [0..1] to I_ProductPlantBasic as _prplant         on  $projection.Product = _prplant.Product
                                                                and $projection.Plant   = _prplant.Plant

  association [0..1] to I_ProductText       as _product         on  $projection.Product = _product.Product
                                                                and _product.Language   = $session.system_language

  association [0..1] to I_RegionText        as _RegionText      on  Supplier.Region  = _RegionText.Region
                                                                and Supplier.Country = _RegionText.Country


{

  key bitem.BillingDocument,
  key bitem.BillingDocumentItem            as ITEM,
  key bitem.CompanyCode                    as CompanyCode,
      bitem.BillingDocumentItemText        as Item_Description,
      bitem.CreationDate                   as Created_On,
      bitem.CreatedByUser                  as Created_By,
      bitem.CreationTime                   as Time,
      bitem.Product,
      bitem.Plant,
      bitem.ItemWeightUnit,

      details.CompanyName                  as CompanyName,
      details.CompanyAddress               as CompanyAddress,
      details.CompanyGstin                 as GSTINNo,
      details.CompanyEmail                 as CompanyEmail,
      details.LogoBase64                   as CompanyLogo,

      @Semantics.quantity.unitOfMeasure: 'ItemWeightUnit'
      bitem.ItemNetWeight,

      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      bitem.ItemGrossWeight,

      bitem.TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      bitem.NetAmount,

      @Semantics.amount.currencyCode : 'TransactionCurrency'
      bitem.TaxAmount,

      bitem.TaxCode,
      bitem.BillingQuantityUnit,

      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      bitem.BillingQuantity,

      bitem.ProfitCenter,
      bitem.PayerParty,
      bitem.BillingDocumentDate            as BillingDate,
      //bitem.Country,
      _BillingDocument.YY1_VechicleNo_BDH,
      _BillingDocument.YY1_ModeofDispatch_BDH,
      _BillingDocument.YY1_Remark_BDH,
      _BillingDocument.BillingDocumentType as BillingType,

      _RegionText.RegionName,
      Supplier.Region,
      Supplier.SupplierName,
      Supplier.SupplierFullName,
      Supplier.TaxNumber3,
      Supplier.PhoneNumber1,
      Supplier.BusinessPartnerPanNumber,
      Address.CityName,
      Address.PostalCode,
      Address.StreetName,
      Address.StreetPrefixName1,
      Address.StreetPrefixName2,
      Address.StreetSuffixName1,
      Address.StreetSuffixName2,
      Address.AddressID,
      _prplant.ConsumptionTaxCtrlCode      as Control_Code,
      _product.ProductName                 as ProductDescription,

      eway.SCEWayBillNo

}
where
  _BillingDocument.BillingDocumentType = 'JSN'
