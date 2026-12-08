@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Packing List Report'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PACK_LIST_REPORT
  as select from    I_BillingDocumentItem as item

    left outer join I_BillingDocument     as Head    on Head.BillingDocument = item.BillingDocument

    left outer join I_Plant               as plant   on item.Plant = plant.Plant

    left outer join I_Customer            as cust    on cust.Customer = item.SoldToParty

    left outer join I_SalesDocument       as sdoc    on sdoc.SalesDocument = item.SalesDocument

    left outer join I_Product             as product on product.Product = item.Product


{
  key item.BillingDocument            as InovoiceNo,
  key item.BillingDocumentItem        as ItemNo,
      item.Product                    as Material,
      item.BillingDocumentItemText    as NewDescriptionOfGoods,
      item.BillingQuantityUnit        as MaterialUnit,
      @Semantics.quantity.unitOfMeasure: 'MaterialUnit'
      item.BillingQuantity            as Quantity,
      item.Plant                      as Plant,
      item._CompanyCode.CompanyCodeName,
      item._CompanyCode.CompanyCode,
      item.SalesDocument              as OrderNo,
      item.CreationDate               as OrderDate,

      sdoc.CustomerPurchaseOrderDate  as PoRefDate,
      cust.CustomerName               as CustomerName,
      plant.PlantName                 as plantname,

      product.WeightUnit,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      product.NetWeight               as itemwt,

      Head.PurchaseOrderByCustomer    as PoRefNo,
      Head.TransactionCurrency        as Currency,
      Head.BillingDocumentDate        as InvoiceDate,
      Head.AccountingExchangeRate     as CurrencyRate,
      Head.YY1_Countryoforigin_BDH    as CountryOfOrigin,
      Head.YY1_PortofDischarge_BDH    as PortOfDischarge,
      Head.YY1_PortofLoading_BDH      as PortOfLoading,
      Head.YY1_Finaldestination_BDH   as FinalDestination,
      Head.YY1_Precarrageby_BDH       as PreCarriageBy,
      Head.YY1_Countryofdischarge_BDH as CountryOfDischarge,
      Head.YY1_CountryofFinaldest_BDH as CountryOfFinalDestination,
      Head.YY1_Placeofreceiptprec_BDH as PlacePreCarriage,
      Head.YY1_ContainerNo_BDH        as ContainerNo,
      Head.SoldToParty                as Customer


}
where
      Head.BillingDocumentType = 'F2'
  and Head.DistributionChannel = '20'
