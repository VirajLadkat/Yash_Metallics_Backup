@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'JV Print CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_JVPrint
  as select from    I_OperationalAcctgDocItem as opaccdoc

    left outer join I_GLAccountText           as glacc    on glacc.GLAccount = opaccdoc.GLAccount

    left outer join I_Supplier                as supplier on supplier.Supplier = opaccdoc.Supplier

    left outer join I_Customer                as customer on customer.Customer = opaccdoc.Customer

    left outer join ZR_LOGO_INFO              as logo     on logo.Plant = right(opaccdoc.ProfitCenter, 4)
{
  key opaccdoc.CompanyCode,
  key opaccdoc.AccountingDocument,
  key opaccdoc.FiscalYear,
  key opaccdoc.AccountingDocumentItem,
      opaccdoc.Plant,
      opaccdoc.ProfitCenter,
      opaccdoc.DocumentItemText,
      opaccdoc.GLAccount,
      opaccdoc.Customer,
      opaccdoc.Supplier,
      opaccdoc.BusinessPlace,
      opaccdoc.PostingDate,
      opaccdoc.DocumentDate,
      @Semantics: { amount : {currencyCode: 'TransactionCurrency'} }
      opaccdoc.AmountInTransactionCurrency,
      opaccdoc._JournalEntry.AccountingDocumentHeaderText,
      opaccdoc._JournalEntry.DocumentReferenceID,
      opaccdoc.TransactionCurrency,
      opaccdoc.CompanyCodeCurrency,
      opaccdoc.AccountingDocumentType,
      
      glacc.GLAccountName,
      glacc.GLAccountLongName,

      supplier.SupplierName,

      customer.CustomerName,

      logo.LogoBase64,
      logo.CompanyAddress,
      logo.CompanyName,
      logo.CompanyGstin,
      logo.CompanyEmail
}
where
     opaccdoc.AccountingDocumentType = 'JV'
  or opaccdoc.AccountingDocumentType = 'SJ'
