//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'View Entity for DEBIT NOTE'
//@Metadata.ignorePropagatedAnnotations: true
//define root view entity ZI_DEBIT_NOTE
//  as select from    I_OperationalAcctgDocItem as item
//
//
//    inner join      I_JournalEntry            as je             on  je.CompanyCode        = item.CompanyCode
//                                                                and je.AccountingDocument = item.AccountingDocument
//                                                                and je.FiscalYear         = item.FiscalYear
//
//    left outer join I_PurchaseOrderItemAPI01  as PurchOrderItem on  PurchOrderItem.PurchaseOrder     = item.PurchasingDocument
//                                                                and PurchOrderItem.PurchaseOrderItem = item.PurchasingDocumentItem
//
//    left outer join I_ProductPlantBasic       as ProductPlant   on  ProductPlant.Plant   = item.Plant
//                                                                and ProductPlant.Product = item.Product
//
//
//    left outer join I_Supplier                as Supplier       on Supplier.Supplier = item.Supplier
//
//    left outer join I_Address_2               as Address        on Address.AddressID = Supplier.AddressID
//
//    left outer join ZR_LOGO_INFO              as Logo           on Logo.Plant = item.Plant
//
//    left outer join I_OperationalAcctgDocItem as CGST           on  CGST.CompanyCode                  = item.CompanyCode
//                                                                and CGST.AccountingDocument           = item.AccountingDocument
//    //                                                                and CGST.AccountingDocumentItem       = item.AccountingDocumentItem
//                                                                and CGST.FiscalYear                   = item.FiscalYear
//                                                                and CGST.TransactionTypeDetermination = 'JIC'
//
//    left outer join I_OperationalAcctgDocItem as SGST           on  SGST.CompanyCode                  = item.CompanyCode
//                                                                and SGST.AccountingDocument           = item.AccountingDocument
//    //                                                                and SGST.AccountingDocumentItem       = item.AccountingDocumentItem
//                                                                and SGST.FiscalYear                   = item.FiscalYear
//                                                                and SGST.TransactionTypeDetermination = 'JIS'
//
//    left outer join I_OperationalAcctgDocItem as IGST           on  IGST.CompanyCode                  = item.CompanyCode
//                                                                and IGST.AccountingDocument           = item.AccountingDocument
//    //                                                                and IGST.AccountingDocumentItem       = item.AccountingDocumentItem
//                                                                and IGST.FiscalYear                   = item.FiscalYear
//                                                                and IGST.TransactionTypeDetermination = 'JII'
//
//
//
//{
//
//  key  item.CompanyCode,
//  key  item.AccountingDocument,
//  key  item.FiscalYear,
//  key  item.AccountingDocumentItem,
//  key  item.Plant,
//
//       //      logo.CompanyCode,
//       Logo.CompanyName                                                                       as CompnayName,
//       Logo.CompanyAddress                                                                    as CompnayAddress,
//       Logo.CompanyGstin                                                                      as GSTINNo,
//       Logo.CompanyEmail                                                                      as CompanyEmail,
//       Logo.LogoBase64                                                                        as CompnayLogo,
//       Logo.CompanyPan,
//
//       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       item.AmountInCompanyCodeCurrency                                                       as Taxable_Value,
//
//       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       CGST.AmountInCompanyCodeCurrency                                                       as CGST,
//
//       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       SGST.AmountInCompanyCodeCurrency                                                       as SGST,
//
//       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       IGST.AmountInCompanyCodeCurrency                                                       as IGST,
//
//
//       case item.TaxCode
//       when 'AA'then cast( '9.00' as abap.dec(5, 2))
//       when 'AC' then cast('14.00' as abap.dec(5,2))
//       when 'AE' then cast('2.5' as abap.dec(5,2))
//       when 'AI' then cast('0' as abap.dec(5,2))
//       else cast( '0.00' as abap.dec(5,2) )
//       end                                                                                    as cgstrate,
//
//       case item.TaxCode
//       when 'AA'then cast( '9.00' as abap.dec(5, 2))
//       when 'AC' then cast('14.00' as abap.dec(5,2))
//       when 'AE' then cast('2.5' as abap.dec(5,2))
//       when 'AI' then cast('0.00' as abap.dec(5,2))
//       else cast( '0.00' as abap.dec(5,2) )
//       end                                                                                    as sgstrate,
//
//       case item.TaxCode
//       when 'AB'then cast( '9.00' as abap.dec(5, 2))
//       when 'AD' then cast('14.00' as abap.dec(5,2))
//       when 'AF' then cast('2.5' as abap.dec(5,2))
//       when 'AJ' then cast('0.00' as abap.dec(5,2))
//       else cast( '0.00' as abap.dec(5,2) )
//       end                                                                                    as Igstrate,
//
//
//
//       // total tax = CGST + SGST + IGST (null-safe)
//       //      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       //      coalesce( CGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
//       //        + coalesce( SGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
//       //        + coalesce( IGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
//       //                                                        as Total_Tax_Amount,
//       // invoice amount = taxable value + total tax
//
//
//       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       item.AmountInCompanyCodeCurrency
//         + coalesce( CGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
//         + coalesce( SGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
//         + coalesce( IGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) ) as Invoice_Amount,
//
//
//       item.TaxCode,
//       item.DocumentItemText,
//       item.GLAccount,
//       item.Supplier,
//       item.InvoiceReference,
//       item.Product,
//       item.PurchasingDocument,
//       item.BusinessPlace,
//       item.OriginalReferenceDocument,
//       item.PostingDate,
//       item.DocumentDate,
//       item.AccountingDocumentType,
//
//       @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//       item.AmountInCompanyCodeCurrency,
//
//       @Semantics.quantity.unitOfMeasure: 'GoodsMovementEntryUnit'
//       item.QuantityInEntryUnit,
//
//       item.BaseUnit,
//       item.IN_HSNOrSACCode,
//       //       HS.ConsumptionTaxCtrlCode,
//       item.CompanyCodeCurrency,
//       item.GoodsMovementEntryUnit,
//
//       item.ChartOfAccounts,
//       item.PurchasingDocumentPriceUnit,
//       item.TransactionTypeDetermination,
//       item._Supplier.SupplierName,
//       item._Supplier.SupplierFullName,
//       item._Supplier.TaxNumber3,
//       item._Supplier.Region,
//       item._Supplier.CityName,
//       item._Supplier.PostalCode,
//       item._Supplier.StreetName,
//       item._Supplier.PhoneNumber1,
//       item._Supplier.BusinessPartnerPanNumber,
//       item._Supplier._EmailAddress.EmailAddress,
//       item._Supplier.AddressID,
//       //       vhno.MaterialDocumentHeaderText as VehicleNo,
//       Address.StreetPrefixName1,
//       Address.StreetPrefixName2,
//       Address.StreetSuffixName1,
//       Address.StreetSuffixName2,
//       Address.DistrictName,
//       Address.HouseNumber,
//       Address.Building,
//
//       @Semantics.amount.currencyCode: 'DocumentCurrency'
//       PurchOrderItem.NetAmount,
//
//       @Semantics.amount.currencyCode: 'DocumentCurrency'
//       PurchOrderItem.NetPriceAmount,
//
//
//       PurchOrderItem.DocumentCurrency,
//
//       ProductPlant.ConsumptionTaxCtrlCode,
//
//       //      cast( '' as abap.char( 20 ) ) as ProductCode,
//       //      cast( '' as abap.char( 20 ) ) as InternalDdocNo,
//
//       item._ProductText.ProductDescription                                                   as ProductDescription,
//       item._JournalEntry.DocumentReferenceID                                                 as DocumentReferenceID,
//
//       item._GLAccountInCompanyCode._Text.GLAccountName                                       as GLAccountName
//}
////where Item.Product is not initial
////where
////  item.Plant is not initial
//where item.AccountingDocumentType ='DG'
//or item.AccountingDocumentType = 'DR'
////or item.AccountingDocumentType = 'RE'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for DEBIT NOTE'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_DEBIT_NOTE
  as select from    I_OperationalAcctgDocItem as operacc
    left outer join I_JournalEntry            as jr    on  jr.AccountingDocument = operacc.AccountingDocument
                                                       and jr.FiscalYear         = operacc.FiscalYear
                                                       and jr.CompanyCode        = operacc.CompanyCode
    left outer join I_Customer                as cust  on cust.Customer = operacc.Customer

    left outer join ZR_LOGO_INFO              as Logo  on  Logo.CompanyCode = jr.CompanyCode
                                                       and Logo.Plant       = operacc.BusinessPlace
    left outer join I_GLAccountText           as gltxt on gltxt.GLAccount = operacc.GLAccount

{
  key operacc.AccountingDocument,
  key operacc.FiscalYear,
  key operacc.CompanyCode,
  key operacc.AccountingDocumentItem,

      Logo.CompanyName,
      Logo.CompanyAddress,
      Logo.CompanyGstin,
      Logo.CompanyPan,
      Logo.CompanyEmail,
      Logo.LogoBase64,
      jr.JournalEntryLastChangeDateTime,
      operacc.AccountingDocumentItemType,

      operacc.FinancialAccountType,
      operacc.SpecialGLCode,
      operacc.SpecialGLTransactionType,
      operacc.DebitCreditCode,
      operacc.TaxCode,
      operacc.WithholdingTaxCode,
      operacc.ValueDate,
      operacc.TransactionTypeDetermination,
      operacc.AssignmentReference,
      operacc.DocumentItemText,
      operacc.CostCenter,
      operacc.Customer,
      operacc.GLAccount,
      gltxt.GLAccountLongName,
      operacc.InvoiceReference,
      operacc.Plant,
      operacc.ProfitCenter,
      operacc.BusinessPlace,
      operacc.LedgerGLLineItem,
      operacc.Segment,
      operacc.AccountingDocumentCategory,
      operacc.PostingDate,
      operacc.DocumentDate,
      operacc.AccountingDocumentType,
      operacc.Product,
      operacc._ProductText.ProductDescription,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      operacc.AmountInCompanyCodeCurrency,
      operacc.CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      operacc.TaxAmountInCoCodeCrcy,
      operacc.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      operacc.AmountInTransactionCurrency,

      operacc.BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      operacc.Quantity,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
        cast( operacc.Quantity as abap.dec( 15, 2 ) )
          * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) )
        as abap.dec( 15, 2 ) )     as Taxable_Amount,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
        ( cast( operacc.Quantity as abap.dec( 15, 2 ) )
            * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) ) )
          * ( case operacc.TaxCode
                when 'BA' then cast( '0.09'  as abap.dec(5,2) )
                when 'BC' then cast( '0.14'  as abap.dec(5,2) )
                when 'BE' then cast( '0.025' as abap.dec(5,3) )
                when 'BI' then cast( '0'     as abap.dec(5,2) )
                else cast( '0.00' as abap.dec(5,2) )
              end )
        as abap.dec( 15, 2 ) )     as CGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
        ( cast( operacc.Quantity as abap.dec( 15, 2 ) )
            * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) ) )
          * ( case operacc.TaxCode
                when 'BA' then cast( '0.09'  as abap.dec(5,2) )
                when 'BC' then cast( '0.14'  as abap.dec(5,2) )
                when 'BE' then cast( '0.025' as abap.dec(5,3) )
                when 'BI' then cast( '0'     as abap.dec(5,2) )
                else cast( '0.00' as abap.dec(5,2) )
              end )
        as abap.dec( 15, 2 ) )     as SGST,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
        ( cast( operacc.Quantity as abap.dec( 15, 2 ) )
            * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) ) )
          * ( case operacc.TaxCode
              when 'BB' then cast( '0.18'    as abap.dec(5,2) )
              when 'BD' then cast( '0.28'   as abap.dec(5,2) )
              when 'BF' then cast( '0.05'  as abap.dec(5,2) )
              when 'BJ' then cast( '0'    as abap.dec(5,2) )
              when 'BX' then cast( '0'    as abap.dec(5,2) )
              else cast( '0.00' as abap.dec(5,2) )
            end  )
            as abap.dec( 15, 2 ) ) as IGST,


      case operacc.TaxCode
      when 'BA'then cast( '9' as abap.dec(5, 2))
      when 'BC' then cast('14' as abap.dec(5,2))
      when 'BE' then cast('2.5' as abap.dec(5,2))
      when 'BI' then cast('0' as abap.dec(5,2))
      else cast( '0.00' as abap.dec(5,2) )
      end                          as cgstrate,

      case operacc.TaxCode
      when 'BA'then cast( '9' as abap.dec(5, 2))
      when 'BC' then cast('14' as abap.dec(5,2))
      when 'BE' then cast('2.5' as abap.dec(5,2))
      when 'BI' then cast('0' as abap.dec(5,2))
      else cast( '0.00' as abap.dec(5,2) )
      end                          as sgstrate,

      case operacc.TaxCode
      when 'BB'then cast( '18.00' as abap.dec(5, 2))
      when 'BD' then cast('28.00' as abap.dec(5,2))
      when 'BF' then cast('5.00' as abap.dec(5,2))
      when 'BJ' then cast('0' as abap.dec(5,2))
      when 'BX' then cast('0' as abap.dec(5,2))
      else cast( '0.00' as abap.dec(5,2) )
      end                          as igstrate,


      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
      cast( operacc.Quantity as abap.dec( 15, 2 ) )
        * cast( operacc.AmountInCompanyCodeCurrency as abap.dec( 15, 2 ) )
        + coalesce(( cast( operacc.Quantity as abap.dec( 15, 2 ) )
            * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) ) )
          * ( case operacc.TaxCode
                when 'BA' then cast( '0.09'  as abap.dec(5,2) )
                when 'BC' then cast( '0.14'  as abap.dec(5,2) )
                when 'BE' then cast( '0.025' as abap.dec(5,3) )
                when 'BI' then cast( '0'     as abap.dec(5,2) )
                else cast( '0.00' as abap.dec(5,2) )
              end ), cast( '0.00' as abap.dec( 15, 2 ) ) )
        + coalesce(( cast( operacc.Quantity as abap.dec( 15, 2 ) )
            * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) ) )
          * ( case operacc.TaxCode
                when 'BA' then cast( '0.09'  as abap.dec(5,2) )
                when 'BC' then cast( '0.14'  as abap.dec(5,2) )
                when 'BE' then cast( '0.025' as abap.dec(5,3) )
                when 'BI' then cast( '0'     as abap.dec(5,2) )
                else cast( '0.00' as abap.dec(5,2) )
              end ), cast( '0.00' as abap.dec( 15, 2 ) ) )
        + coalesce(( cast( operacc.Quantity as abap.dec( 15, 2 ) )
            * cast( operacc.AmountInTransactionCurrency as abap.dec( 15, 2 ) ) )
          * ( case operacc.TaxCode
              when 'BB' then cast( '0.18'    as abap.dec(5,2) )
              when 'BD' then cast( '0.28'   as abap.dec(5,2) )
              when 'BF' then cast( '0.05'  as abap.dec(5,2) )
              when 'BJ' then cast( '0'    as abap.dec(5,2) )
              when 'BX' then cast( '0'    as abap.dec(5,2) )
              else cast( '0.00' as abap.dec(5,2) )
            end  ), cast( '0.00' as abap.dec( 15, 2 ) ) )
            as abap.dec( 15, 2 ))  as Invoice_Amount,

      operacc.OriginalReferenceDocument,
      operacc.ControllingArea,
      operacc.ChartOfAccounts,
      cust.CustomerName,
      cust.AddressID,
      cust.TaxNumber3,
      cust.Region,
      cust.PostalCode,
      cust.CityName,
      cust.StreetName,


      operacc.IN_GSTPlaceOfSupply,
      operacc.IN_HSNOrSACCode,
      jr.AccountingDocumentCreationDate,
      jr.DocumentReferenceID

}
where
  (
    operacc.AccountingDocumentType = 'DR'
  )
//  and  WRX.Plant                 is not initial
