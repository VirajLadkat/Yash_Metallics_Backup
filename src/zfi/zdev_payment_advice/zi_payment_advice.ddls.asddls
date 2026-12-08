@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_PAYMENT_ADVICE cds'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PAYMENT_ADVICE
  as select from    I_OperationalAcctgDocItem as op1
  //  left outer join I_OperationalAcctgDocItem as op2  on  op2.AccountingDocumentItem = '001'
  //                                                          and op2.FiscalYear             = op1.FiscalYear
  //                                                          and op2.AccountingDocument     = op1.AccountingDocument
  //                                                          and op2.CompanyCode            = op1.CompanyCode
  //
  // left outer join I_OperationalAcctgDocItem as op3  on  op3.GLAccount          = '22005104'
  //                                                          and op3.FiscalYear         = op1.FiscalYear
  //                                                          and op3.AccountingDocument = op1.AccountingDocument
  //                                                          and op3.CompanyCode        = op1.CompanyCode
  //
  //  left outer join I_OperationalAcctgDocItem as op4  on  op4.GLAccount          = '22005105'
  //                                                          and op4.FiscalYear         = op1.FiscalYear
  //                                                          and op4.AccountingDocument = op1.AccountingDocument
  //                                                          and op4.CompanyCode        = op1.CompanyCode
  //
  //  left outer join I_OperationalAcctgDocItem as op5  on  op5.GLAccount          = '22005106'
  //                                                          and op5.FiscalYear         = op1.FiscalYear
  //                                                          and op5.AccountingDocument = op1.AccountingDocument
  //                                                          and op5.CompanyCode        = op1.CompanyCode

    left outer join ZR_LOGO_INFO              as logo on logo.CompanyCode = op1.CompanyCode


{
  key op1.CompanyCode,
  key op1.AccountingDocument,
  key op1.FiscalYear,
  key op1.AccountingDocumentItem,
      op1.TransactionTypeDetermination,
      op1.GLAccount,
      op1.HouseBank,
      op1.Product,
      op1.HouseBankAccount,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      op1.AmountInCompanyCodeCurrency,
      op1.TransactionCurrency,
      op1.CompanyCodeCurrency,
      op1.OriginalReferenceDocument,
      op1.AccountingDocumentType,
      //      op2.ClearingJournalEntry           as ClearingJournalEntry_1,
      //      op2.CompanyCode                    as CompanyCode_1,
      op1.ClearingJournalEntry           as ClearingJournalEntry_1,
      op1.CompanyCode                    as CompanyCode_1,
      op1.ClearingJournalEntryFiscalYear as ClearingJournalEntryFiscalY_1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      op2.AmountInTransactionCurrency,
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      op2.WithholdingTaxAmount           as WithholdingTaxAmount_1,
      //      op2.Supplier                       as Supplier_1,
      //      op2.BusinessPlace,
      //      op2.PostingDate                    as PostingDate_1,
      //      op2.DocumentDate                   as DocumentDate_1,
      op1.AmountInTransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      op1.WithholdingTaxAmount           as WithholdingTaxAmount_1,
      op1.Supplier                       as Supplier_1,
      op1.BusinessPlace,
      op1.PostingDate                    as PostingDate_1,
      op1.DocumentDate                   as DocumentDate_1,
      op1._JournalEntry.DocumentReferenceID,
      //      op2._Supplier.SupplierFullName,
      op1._Supplier.SupplierFullName,
      op1.ClearingJournalEntry,
      //      op2.ClearingDate,
      op1.ClearingDate,
      op1.TaxItemGroup,
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      op5.AmountInTransactionCurrency    as AmountInTransactionCurrency_1,
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      op3.AmountInTransactionCurrency    as AmountInTransactionCurrency_2,
      //      @Semantics.amount.currencyCode: 'TransactionCurrency'
      //      op4.AmountInTransactionCurrency    as AmountInTransactionCurrency_3,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      op1.AmountInTransactionCurrency    as AmountInTransactionCurrency_1,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      op1.AmountInTransactionCurrency    as AmountInTransactionCurrency_2,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      op1.AmountInTransactionCurrency    as AmountInTransactionCurrency_3,
      op1.PaymentReference,
      op1._JournalEntry.IsReversed,
      logo.CompanyName,
      logo.CompanyAddress,
      logo.CompanyGstin,
      logo.CompanyPan,
      logo.CompanyEmail,
      logo.LogoBase64
}
where
  (
       op1.TransactionTypeDetermination = 'WRX'
    or op1.TransactionTypeDetermination = 'RKA'
    or op1.TransactionTypeDetermination = 'KBS'
    or op1.TransactionTypeDetermination = 'EGK'
    or op1.TransactionTypeDetermination = ''
  )
