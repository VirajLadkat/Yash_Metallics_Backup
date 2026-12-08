@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'credit note'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CREDIT_NOTE
  as select from    I_OperationalAcctgDocItem as operacc
    left outer join I_JournalEntry            as jr   on  jr.AccountingDocument = operacc.AccountingDocument
                                                      and jr.FiscalYear         = operacc.FiscalYear
                                                      and jr.CompanyCode        = operacc.CompanyCode
    left outer join I_Customer                as cust on cust.Customer = operacc.Customer

    left outer join ZR_LOGO_INFO              as Logo on  Logo.CompanyCode = jr.CompanyCode
                                                      and Logo.Plant       = operacc.BusinessPlace
    left outer join I_GLAccountText as gltxt on gltxt.GLAccount = operacc.GLAccount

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
       operacc.AccountingDocumentType       =  'RV'
    or operacc.AccountingDocumentType       =  'DG'
    or operacc.AccountingDocumentType       =  'DR'
  )
 // and  operacc.FinancialAccountType         != 'D'
 // and  operacc.TransactionTypeDetermination != 'JOC'
 // and  operacc.TransactionTypeDetermination != 'JOS'
 // and  operacc.TransactionTypeDetermination != 'JOI'
