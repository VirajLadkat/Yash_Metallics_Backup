@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Open Items'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_OpenItems1
  as select from I_OperationalAcctgDocItem as a
     
    left outer join I_CustomerCompany as _Customer
    on  _Customer.Customer = a.Customer
    and _Customer.CompanyCode = a.CompanyCode
    
    left outer join I_Customer        as _CustomerMD
    on  _CustomerMD.Customer = a.Customer
{
      key a.CompanyCode,
      key a.FiscalYear,
      key a.AccountingDocument             as JournalEntry,    
      key a.AccountingDocumentItem,
      key a.Customer,          
      _CustomerMD.CustomerName          as CustomerName,
      a.AccountingDocumentType         as JournalEntryType,     
      a.DocumentItemText               as ItemText,             
      a.PostingDate                    as JournalEntryDate,     
      a.NetDueDate,                                             
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      a.AmountInCompanyCodeCurrency    as Amount,               
      a.CompanyCodeCurrency,
      a.FinancialAccountType           as AccountType,          
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.AmountInTransactionCurrency    as AdditionalCurrency1,  
      a.TransactionCurrency,
      a.AlternativeGLAccount           as AlternGLAccount,      
      a.ClearingAccountingDocument,
      a.ClearingDate,
      _Customer.ReconciliationAccount,
      a.AssignmentReference
      
      
}
where
      a.ClearingAccountingDocument = ''
  and a.ClearingDate               = '00000000'
  and a.FinancialAccountType       = 'D'
  and (
 
       a.AccountingDocumentType  = 'RV'
      or a.AccountingDocumentType  = 'DR'
      or a.AccountingDocumentType  = 'DG'
      or a.AccountingDocumentType  = 'UE'
      )
      
