@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Register - Root'
define root view entity ZI_SalesRegisterItem
  as select from    I_BillingDocument     as BillingDocument

    inner join      I_BillingDocumentItem as BillingItem on BillingDocument.BillingDocument = BillingItem.BillingDocument

// ADDED BY 102889
    left outer join I_SalesDocumentItem as salesitem on  salesitem.SalesDocument     = BillingItem.SalesDocument
                                                     and salesitem.SalesDocumentItem = BillingItem.SalesDocumentItem

    left outer join I_SalesDocument     as salesHead on  salesHead.SalesDocument     = BillingItem.SalesDocument
// till here

    left outer join zdt_gateout_item      as Gateout     on  BillingItem.BillingDocument     = Gateout.challan_no
                                                         and BillingItem.BillingDocumentItem = Gateout.item_no

    left outer join zdt_gate_out          as GateoutHdr  on  Gateout.gate_out_no = GateoutHdr.gate_out_no
                                                         and Gateout.challan_no  = GateoutHdr.challan_no




  association [0..1] to I_CustomerSalesArea        as _CustSalesArea     on  BillingDocument.PayerParty          = _CustSalesArea.Customer
                                                                         and BillingDocument.SalesOrganization   = _CustSalesArea.SalesOrganization
                                                                         and BillingDocument.DistributionChannel = _CustSalesArea.DistributionChannel
                                                                         and BillingDocument.Division            = _CustSalesArea.Division

  association [0..1] to I_Businesspartnertaxnumber as _PayerTax          on  BillingDocument.PayerParty = _PayerTax.BusinessPartner

  // Add pricing pivot association
  association [0..1] to ZI_SR_PricingPivot         as _PricingPivot      on  BillingDocument.BillingDocument = _PricingPivot.BillingDocument
                                                                         and BillingItem.BillingDocumentItem = _PricingPivot.BillingDocumentItem

  //  association [0..1] to I_JournalEntryItem         as _JrnalEntryItem on  BillingItem.BillingDocument   = _JrnalEntryItem.InvoiceReference
  //                                                                      and _JrnalEntryItem.GLAccountType = 'P'

  association [0..1] to ZI_HelperJournalItem       as _HelperJournalItem on  BillingItem.BillingDocument     = _HelperJournalItem.ReferenceDocument
                                                                         and BillingItem.BillingDocumentItem = _HelperJournalItem.ReferenceDocumentItem





  association [0..1] to I_ProductPlantBasic        as _ProductPlant      on  BillingItem.Product = _ProductPlant.Product
                                                                         and BillingItem.Plant   = _ProductPlant.Plant

  association [0..1] to I_Customer                 as _Customer          on  BillingItem.SoldToParty = _Customer.Customer

  association [0..1] to zdt_asn                    as _ZDASN             on  BillingItem.BillingDocument = _ZDASN.invoicenumber

  association [0..1] to zdt_lrno                   as _ZDALR             on  BillingItem.BillingDocument = _ZDALR.invoicenumber

  association [0..1] to zdt_grr                    as _ZDAGRR            on  BillingItem.BillingDocument = _ZDAGRR.invoicenumber

  association [0..1] to I_BusinessPartner          as _Transportername   on  BillingDocument.YY1_DomesticTrans_BDH = _Transportername.BusinessPartner


{
  key BillingItem.BillingDocument,
  key BillingItem.BillingDocumentItem,

      BillingItem.SalesDocument                                                          as SalesOrderNumber,
      BillingItem.ReferenceSDDocument                                                    as DeliveryNumber,
      BillingItem.Product                                                                as Material,
      BillingItem.CreationDate                                                           as Creationdate,
      BillingItem.SoldToParty                                                            as Customer,
      BillingDocument.BillingDocumentDate                                                as InvoiceDate,
      BillingDocument.CreationDate                                                       as GenerationDate,
      BillingDocument.BillingDocumentType                                                as DocumentType,
      BillingDocument.PayerParty                                                         as CustomerNumber,
      BillingDocument.CustomerGroup                                                      as CustomerGroupCode,
      BillingDocument.DistributionChannel                                                as Distribution_channel,
      BillingDocument.Division                                                           as Division,
      BillingDocument.YY1_BillPassNo_BDH                                                 as billpasno,
      BillingDocument.YY1_BillPassDate_BDH                                               as billpasdate,
      BillingDocument.YY1_PortofLoading_BDH                                              as portname,
      BillingDocument.YY1_Remark_BDH                                                     as Remark,
      BillingDocument.YY1_VechicleNo_BDH                                                 as vehicleno,
      // added by 102889
      BillingDocument.BillingDocumentIsCancelled                                         as InvoiceCancelledStatus,
      salesitem.SalesDocumentType                                                        as SaleOrderDocType,
      salesHead.SalesDocumentType                                                        as SaleOrderDocTypeHead,

      //      BillingDocument.YY1_DomesticTrans_BDH                               as Transportname,
      _Transportername.BusinessPartnerName                                               as Transportname,
      BillingItem.Plant                                                                  as PlantCode,
      _CustSalesArea.AccountByCustomer                                                   as VendorCode,
      BillingDocument.PurchaseOrderByCustomer                                            as CustomerPONumber,
      _PayerTax.BPTaxNumber                                                              as GSTIN,
      BillingItem.BillingDocumentItemText                                                as ItemDescription,
      BillingItem.Product                                                                as PartNumber,
      //      BillingItem.ItemGrossWeight                                         as Weight,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      BillingItem.BillingQuantity                                                        as Quantity,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      //      BillingItem.ItemGrossWeight * BillingItem.BillingQuantity           as TotalWeight,
      BillingItem.ItemNetWeight                                                          as TotalWeight,

      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      cast( BillingItem.ItemNetWeight / BillingItem.BillingQuantity as abap.quan(13,3) ) as Weight,


      BillingItem.BaseUnit                                                               as Unit,
      BillingItem.ItemWeightUnit                                                         as WeightUnit,
      BillingItem.BillingQuantityUnit                                                    as BillingQuantityUnit,
      @Semantics.amount.currencyCode: 'Currency'
      BillingItem.TaxAmount                                                              as Totaltaxvalue,
      cast( BillingItem.ItemWeightUnit as dd_cds_calculated_unit)                        as TotalWeightUnit,
      cast( BillingItem.ItemWeightUnit as dd_cds_calculated_unit)                        as WeightUnitCalc,
      BillingDocument.TransactionCurrency                                                as Currency,
      BillingDocument.AccountingExchangeRate                                             as CurrencyRate,
      //customer
      _Customer.CustomerName                                                             as Customer_name,
      _Customer.AddressSearchTerm2                                                       as Plant,
      // Pricing fields from pivot
      cast( _PricingPivot.BasicAmount as abap.dec(15,2) )                                as BasicAmount,
      cast( _PricingPivot.BasicRate as abap.dec( 15, 2 ) )                               as BasicRate,
      cast( _PricingPivot.AssessedAmount as abap.dec(15,2) )                             as AssessedAmount,
      cast( _PricingPivot.CGSTAmount as abap.dec(15,2) )                                 as CGSTAmount,
      cast( _PricingPivot.SGSTAmount as abap.dec(15,2) )                                 as SGSTAmount,
      cast( _PricingPivot.IGSTAmount as abap.dec(15,2) )                                 as IGSTAmount,
      cast( _PricingPivot.TotalTaxAmount as abap.dec(15,2) )                             as TotalTaxAmount,
      cast( _PricingPivot.RoundingAmount as abap.dec(15,2) )                             as Roundingamount,
      cast( _PricingPivot.TotalTaxAmount as abap.dec(15,2) ) +
      cast( _PricingPivot.TCSAmount as abap.dec(15,2) ) +
      cast( _PricingPivot.AssessedAmount as abap.dec(15,2) )                             as TotalAmount,
      _PricingPivot.CGSTRate                                                             as TaxRateCGST,
      _PricingPivot.SGSTRate                                                             as TaxRateSGST,
      _PricingPivot.IGSTRate                                                             as TaxRateIGST,
      cast( _PricingPivot.TCSRate as abap.dec( 15, 2 ) )                                 as TCSrate,
      cast( _PricingPivot.TCSAmount as abap.dec( 15, 2 ) )                               as TCSamount,
      _PricingPivot.TotalTaxRate,
      cast( _PricingPivot.FCRate as abap.dec( 15, 2 ) )                                  as FCRate,
      _PricingPivot.FCAmount                                                             as FCAmount,
      //      _PricingPivot.TaxRate                                               as Taxrate,
      cast( _PricingPivot.TaxRate as abap.dec( 15, 2 ) )                                 as Taxrate,
      //      _JrnalEntryItem.GLAccount                                           as SalesAccount,

      _HelperJournalItem.GLAccount                                                       as GLAccount,
      _HelperJournalItem.GLAccountName                                                   as GLAccountName,

      case
       when _HelperJournalItem.GLAccount is not initial
        and _HelperJournalItem.GLAccountName is not initial
       then
         concat_with_space(
           _HelperJournalItem.GLAccount,
           concat( concat( '(', _HelperJournalItem.GLAccountName ), ')' ),
           1
         )
       else coalesce(_HelperJournalItem.GLAccount, '')
      end                                                                                as salesAccount,

      _ProductPlant.ConsumptionTaxCtrlCode                                               as ChapterHSNNumber,
      Gateout.gate_out_no                                                                as gateoutno,
      GateoutHdr.gate_out_date                                                           as gateoutdate,
      _ZDASN.asnno                                                                       as Asn_no,
      _ZDALR.lrnumber                                                                    as Lr_no,
      _ZDALR.lrdate                                                                      as Lr_date,
      _ZDAGRR.grrnumber                                                                  as Grn_no,
      _ZDAGRR.grrdate                                                                    as Grn_date,
      _ZDAGRR.grrqty                                                                     as Grn_Qty,



      // Total - multiply AssessedAmount (CURR) with TaxAmount (CURR) by casting to DECIMAL first
      @Semantics.amount.currencyCode: 'Currency'
      cast(_PricingPivot.AssessedAmount as abap.dec(15,2)) *
                            cast(BillingItem.TaxAmount as abap.dec(15,2))                as Total

}
where
//      salesHead.SalesDocumentType = 'TA'       
//  and (
//        ( BillingDocument.BillingDocumentType = 'F2'
//          and BillingDocument.BillingDocumentIsCancelled is initial )
//     or BillingDocument.BillingDocumentType = 'S1'
//      )
BillingDocument.AccountingTransferStatus = 'C'
and
  (
        BillingDocument.BillingDocumentType = 'F2'
    and BillingDocument.BillingDocumentIsCancelled is initial
    and salesHead.SalesDocumentType = 'TA'
  )
  or BillingDocument.BillingDocumentType = 'S1'
