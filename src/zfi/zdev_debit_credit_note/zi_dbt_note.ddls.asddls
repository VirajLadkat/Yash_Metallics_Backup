///////// SUPPLIER DEBIT NOTE 102889//////////
// WE USED THIS IN SERVICE DEFINITION USING ALIAS AS ZC_DEBIT_NOTE Main Point //////////
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Debit Note New'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_DBT_NOTE
  as select from    I_JournalEntry            as je

    left outer join I_OperationalAcctgDocItem as WRX      on  WRX.CompanyCode                    = je.CompanyCode
                                                          and WRX.AccountingDocument             = je.AccountingDocument
                                                          and WRX.FiscalYear                     = je.FiscalYear
                                                          and (
                                                             WRX.TransactionTypeDetermination    = 'WRX'
                                                             or WRX.TransactionTypeDetermination = ''
                                                           )

    left outer join I_PurchaseOrderItemAPI01  as item     on  item.PurchaseOrder     = WRX.PurchasingDocument
                                                          and item.PurchaseOrderItem = WRX.PurchasingDocumentItem


    left outer join I_OperationalAcctgDocItem as KBS      on  KBS.CompanyCode                  = je.CompanyCode
                                                          and KBS.AccountingDocument           = je.AccountingDocument
                                                          and KBS.FiscalYear                   = je.FiscalYear
                                                          and KBS.TransactionTypeDetermination = 'KBS'
                                                          and KBS.AccountingDocumentItemType   is initial

    left outer join I_OperationalAcctgDocItem as CGST     on  CGST.CompanyCode                  = je.CompanyCode
                                                          and CGST.AccountingDocument           = je.AccountingDocument
                                                          and CGST.FiscalYear                   = je.FiscalYear
                                                          and CGST.TransactionTypeDetermination = 'JIC'
                                                          and CGST.TaxItemAcctgDocItemRef       = WRX.TaxItemAcctgDocItemRef

    left outer join I_OperationalAcctgDocItem as SGST     on  SGST.CompanyCode                  = je.CompanyCode
                                                          and SGST.AccountingDocument           = je.AccountingDocument
                                                          and SGST.FiscalYear                   = je.FiscalYear
                                                          and SGST.TransactionTypeDetermination = 'JIS'
                                                          and SGST.TaxItemAcctgDocItemRef       = WRX.TaxItemAcctgDocItemRef

    left outer join I_OperationalAcctgDocItem as IGST     on  IGST.CompanyCode                  = je.CompanyCode
                                                          and IGST.AccountingDocument           = je.AccountingDocument
                                                          and IGST.FiscalYear                   = je.FiscalYear
                                                          and IGST.TransactionTypeDetermination = 'JII'
                                                          and IGST.TaxItemAcctgDocItemRef       = WRX.TaxItemAcctgDocItemRef

    left outer join I_OperationalAcctgDocItem as RCMCGST  on  RCMCGST.CompanyCode                  = je.CompanyCode
                                                          and RCMCGST.AccountingDocument           = je.AccountingDocument
                                                          and RCMCGST.FiscalYear                   = je.FiscalYear
                                                          and RCMCGST.TransactionTypeDetermination = 'JRC'
                                                          and RCMCGST.TaxItemAcctgDocItemRef       = WRX.TaxItemAcctgDocItemRef

    left outer join I_OperationalAcctgDocItem as RCMSGST  on  RCMSGST.CompanyCode                  = je.CompanyCode
                                                          and RCMSGST.AccountingDocument           = je.AccountingDocument
                                                          and RCMSGST.FiscalYear                   = je.FiscalYear
                                                          and RCMSGST.TransactionTypeDetermination = 'JRS'
                                                          and RCMSGST.TaxItemAcctgDocItemRef       = WRX.TaxItemAcctgDocItemRef

    left outer join I_OperationalAcctgDocItem as RCMIGST  on  RCMIGST.CompanyCode                  = je.CompanyCode
                                                          and RCMIGST.AccountingDocument           = je.AccountingDocument
                                                          and RCMIGST.FiscalYear                   = je.FiscalYear
                                                          and RCMIGST.TransactionTypeDetermination = 'JRI'
                                                          and RCMIGST.TaxItemAcctgDocItemRef       = WRX.TaxItemAcctgDocItemRef
//
    left outer join I_OperationalAcctgDocItem as GL       on  GL.CompanyCode                  = je.CompanyCode
                                                          and GL.AccountingDocument           = je.AccountingDocument
                                                          and GL.FiscalYear                   = je.FiscalYear
                                                          and GL.TransactionTypeDetermination = 'KBS'
                                                          and GL.AccountingDocumentItemType   = 'S'
                                                          and GL.GLAccount                    = '0066000053'

    left outer join I_Supplier                as Supplier on Supplier.Supplier = KBS.Supplier

    left outer join I_Address_2               as Address  on Address.AddressID = Supplier.AddressID
    left outer join ZR_LOGO_INFO              as Logo     on  Logo.Plant       = WRX.BusinessPlace
                                                          and Logo.CompanyCode = WRX.CompanyCode

{
  key je.CompanyCode,
  key je.AccountingDocument,
  key je.FiscalYear,
  key WRX.AccountingDocumentItem,
  key WRX.Plant,

      Logo.CompanyName                                                                     as CompnayName,
      Logo.CompanyAddress                                                                  as CompnayAddress,
      Logo.CompanyGstin                                                                    as GSTINNo,
      Logo.CompanyEmail                                                                    as CompanyEmail,
      Logo.LogoBase64                                                                      as CompnayLogo,
      Logo.CompanyPan,


      KBS.Supplier                                                                         as Supplier,
      Supplier.SupplierName,
      Supplier.SupplierFullName,
      Supplier.TaxNumber3,
      Supplier.Region,
      Supplier.CityName,
      Supplier.PostalCode,
      Supplier.StreetName,
      Supplier.BusinessPartnerPanNumber,
      Address.StreetPrefixName1,
      Address.StreetPrefixName2,
      Address.HouseNumber,
      Address.Building,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      WRX.AmountInCompanyCodeCurrency                                                      as Taxable_Value,

      //      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      //      RCM.AmountInCompanyCodeCurrency                                                      as RCMTaxable_Value,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      CGST.AmountInCompanyCodeCurrency                                                     as CGSTAMT,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      SGST.AmountInCompanyCodeCurrency                                                     as SGSTAMT,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      IGST.AmountInCompanyCodeCurrency                                                     as IGSTAMT,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      RCMCGST.AmountInCompanyCodeCurrency                                                  as RCMCGSTAMT,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      RCMSGST.AmountInCompanyCodeCurrency                                                  as RCMSGSTAMT,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      RCMIGST.AmountInCompanyCodeCurrency                                                  as RCMIGSTAMT,

//      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//      GL.AmountInCompanyCodeCurreny                                                       as ROUNDINGOFFAMT,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      GL.AmountInCompanyCodeCurrency                                                       as ROUNDINGOFFAMT,

      case WRX.TaxCode
      when 'AA'then cast( '9.00' as abap.dec(5, 2))
      when 'AC' then cast('14.00' as abap.dec(5,2))
      when 'AE' then cast('2.5' as abap.dec(5,2))
      when 'AI' then cast('0' as abap.dec(5,2))
      when 'RA' then cast('9.00' as abap.dec(5,2))
      when 'RC' then cast('14.00' as abap.dec(5,2))
      when 'RE' then cast('2.5' as abap.dec(5,2))
      else cast( '0.00' as abap.dec(5,2) )
      end                                                                                  as cgstrate,

      case WRX.TaxCode
      when 'AA'then cast( '9.00' as abap.dec(5, 2))
      when 'AC' then cast('14.00' as abap.dec(5,2))
      when 'AE' then cast('2.5' as abap.dec(5,2))
      when 'AI' then cast('0.00' as abap.dec(5,2))
      when 'RA' then cast('9.00' as abap.dec(5,2))
      when 'RC' then cast('14.00' as abap.dec(5,2))
      when 'RE' then cast('2.5' as abap.dec(5,2))
      else cast( '0.00' as abap.dec(5,2) )
      end                                                                                  as sgstrate,

      case WRX.TaxCode
      when 'AB'then cast( '9.00' as abap.dec(5, 2))
      when 'AD' then cast('28.00' as abap.dec(5,2))
      when 'AF' then cast('5.00' as abap.dec(5,2))
      when 'AJ' then cast('0.00' as abap.dec(5,2))
      when 'RB' then cast('18.00' as abap.dec(5,2))
      when 'RD' then cast('28.00' as abap.dec(5,2))
      when 'RF' then cast('5.00' as abap.dec(5,2))
      else cast( '0.00' as abap.dec(5,2) )
      end                                                                                  as Igstrate,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      WRX.AmountInCompanyCodeCurrency
        + coalesce( CGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
        + coalesce( SGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
        + coalesce( IGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
        + coalesce( RCMCGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
        + coalesce( RCMSGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
        + coalesce( RCMIGST.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) )
         + coalesce( GL.AmountInTransactionCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) ) as Invoice_Amount,
//        + coalesce( GL.AmountInCompanyCodeCurrency, cast( '0.00' as abap.curr( 23, 2 ) ) ) as Invoice_Amount,


      WRX.TaxCode,
      WRX.GLAccount,
      WRX.InvoiceReference,
      WRX.Product,
      WRX.PurchasingDocument,
      WRX.BusinessPlace,
      WRX.OriginalReferenceDocument,
      WRX.PostingDate,
      WRX.DocumentDate,
      WRX.AccountingDocumentType,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      WRX.AmountInCompanyCodeCurrency,

      @Semantics.quantity.unitOfMeasure: 'GoodsMovementEntryUnit'
      WRX.QuantityInEntryUnit,

      WRX.ChartOfAccounts,
      WRX.PurchasingDocumentPriceUnit,
      WRX.TransactionTypeDetermination,

      WRX.BaseUnit,
      WRX.IN_HSNOrSACCode,
      WRX.CompanyCodeCurrency,
      WRX.GoodsMovementEntryUnit,

      WRX._ProductText.ProductDescription                                                  as ProductDescription,
      WRX._JournalEntry.DocumentReferenceID                                                as DocumentReferenceID,

      WRX._GLAccountInCompanyCode._Text.GLAccountName                                      as GLAccountName,

      item.PurchaseOrderItemText                                                           as service
}

where
  (
       je.AccountingDocumentType = 'RD'
    or je.AccountingDocumentType = 'RE'
    or je.AccountingDocumentType = 'RS'
    or je.AccountingDocumentType = 'CM'

  )
