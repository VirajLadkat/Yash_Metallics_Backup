//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Bank Reco Accounting Doc Details'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_BANKRECO_REPORT
//  as select from I_OperationalAcctgDocItem as a
//  association [0..*] to I_OutgoingCheck as _ogc on _ogc.PaymentDocument = a.AccountingDocument
//  
//{
//  key a.CompanyCode,
//  key a.AccountingDocument,
//  key a.FiscalYear,
//  key a.AccountingDocumentItem,
//      a.ClearingDate,
//      a.DebitCreditCode,
//      a.Supplier,
//      a.Customer,
//      a.PostingDate,
//      a.DocumentDate,
//      a.HouseBank,
//      a.HouseBankAccount,
//      @Semantics.amount.currencyCode: 'TransactionCurrency'
//      a.AmountInTransactionCurrency,
//      a._Supplier.SupplierName,
//      a._Customer.CustomerName,
//      a.TransactionCurrency,
//      a.AssignmentReference,
//      a.BusinessPlace,
//      a.AccountingDocumentType,
//      a.GLAccount,
//      a._GLAccountInCompanyCode._Text.GLAccountName,
//      a.ChartOfAccounts,
//      a.ClearingJournalEntry,
//      a.ClearingJournalEntryFiscalYear,
//      a.CostCenter,
//      a.ControllingArea,
//      @Semantics.amount.currencyCode: 'BalanceTransactionCurrency'
//      a.AmountInBalanceTransacCrcy,
//      a.BalanceTransactionCurrency,
//      a.ClearingCreationDate,
//      a._JournalEntry.ReverseDocument,
//      a._JournalEntry.ReverseDocumentFiscalYear,
//      a._JournalEntry.IsReversed,
//      a._JournalEntry.AccountingDocumentHeaderText,
//      a._JournalEntry.DocumentReferenceID,
//      a.DocumentItemText,
//      _ogc.OutgoingCheque,
//      _ogc.ChequeVoidReason,
//      _ogc.VoidedChequeUsage,
//      _ogc.ChequeStatus,
//       case
//        when a.ClearingJournalEntry = ''
//        then 'Not Cleared'
//        else 'Cleared'
//    end as ClearingStatus
//}
//where
//  (
//       a.AccountingDocumentType = 'KZ'
//    or a.AccountingDocumentType = 'DZ'
//    or a.AccountingDocumentType = 'VA'
//    or a.AccountingDocumentType = 'CA'
//    or a.AccountingDocumentType = 'CJ'
//    or a.AccountingDocumentType = 'JV'
//    or a.AccountingDocumentType = 'TD'
//    or a.AccountingDocumentType = 'UE'
//  )
//  and a.ClearingJournalEntry = ''
//
//
//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Bank Reco Accounting Doc Details'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_BANKRECO_REPORT
//  as select from I_OperationalAcctgDocItem as a
//{
//  key a.CompanyCode,
//  key a.AccountingDocument,
//  key a.FiscalYear,
//  key a.AccountingDocumentItem,
//
//      // Particulars
//      cast(
//        case
//          when a.Customer <> ''
//            then cast( a._Customer.CustomerName as abap.char(80) )
//          when a.Supplier <> ''
//            then cast( a._Supplier.SupplierName as abap.char(80) )
//          else cast( a._GLAccountInCompanyCode._Text.GLAccountName as abap.char(80) )
//        end as abap.char(80) )                         as Particulars,
//
//      a.HouseBank,
//      a.ClearingDate,
//      a.PostingDate,
//      a.AssignmentReference,
//      a.DebitCreditCode,
//
//      a.TransactionCurrency,
//
//      // Payments = credit (H)
//      @Semantics.amount.currencyCode: 'TransactionCurrency'
//      cast(
//        case when a.DebitCreditCode = 'H'
//             then abs( a.AmountInTransactionCurrency )
//             else cast( 0 as abap.curr(23,2) )
//        end as abap.curr(23,2) )                       as Payments,
//
//      // Receipts = debit (S)
//      @Semantics.amount.currencyCode: 'TransactionCurrency'
//      cast(
//        case when a.DebitCreditCode = 'S'
//             then abs( a.AmountInTransactionCurrency )
//             else cast( 0 as abap.curr(23,2) )
//        end as abap.curr(23,2) )                       as Receipts,
//
//      // Status
//      cast(
//        case
//          when a.ClearingJournalEntry = '' then 'Not Cleared'
//          else 'Cleared'
//        end as abap.char(15) )                         as ClearingStatus
//}
//where
//  (
//       a.AccountingDocumentType = 'KZ'
//    or a.AccountingDocumentType = 'DZ'
//    or a.AccountingDocumentType = 'VA'
//    or a.AccountingDocumentType = 'CA'
//    or a.AccountingDocumentType = 'CJ'
//    or a.AccountingDocumentType = 'JV'
//    or a.AccountingDocumentType = 'TD'
//    or a.AccountingDocumentType = 'UE'
//  )
//  and a.ClearingJournalEntry = ''


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Reco Accounting Doc Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BANKRECO_REPORT
  as select from I_OperationalAcctgDocItem as a
    left outer join ZI_BANKRECO_PARTY as p
      on  p.CompanyCode        = a.CompanyCode
      and p.AccountingDocument = a.AccountingDocument
      and p.FiscalYear         = a.FiscalYear
    left outer join I_Customer as c
      on c.Customer = p.Customer
    left outer join I_Supplier as s
      on s.Supplier = p.Supplier
      
     
{
  key a.CompanyCode,
  key a.AccountingDocument,
  key a.FiscalYear,
  key a.AccountingDocumentItem,

      // Particulars: customer name, else supplier name, else G/L name
      cast(
        case
          when p.Customer <> ''
            then cast( c.CustomerName as abap.char(80) )
          when p.Supplier <> ''
            then cast( s.SupplierName as abap.char(80) )
          else cast( a._GLAccountInCompanyCode._Text.GLAccountName as abap.char(80) )
        end as abap.char(80) )                         as Particulars,

      a.HouseBank,
      a.ClearingDate,
      a.PostingDate,
      a.AssignmentReference,
      a.DebitCreditCode,

      a.TransactionCurrency,

      // Payments = credit (H)
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
        case when a.DebitCreditCode = 'H'
             then abs( a.AmountInTransactionCurrency )
             else cast( 0 as abap.curr(23,2) )
        end as abap.curr(23,2) )                       as Payments,

      // Receipts = debit (S)
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast(
        case when a.DebitCreditCode = 'S'
             then abs( a.AmountInTransactionCurrency )
             else cast( 0 as abap.curr(23,2) )
        end as abap.curr(23,2) )                       as Receipts,

      // Status
      cast(
        case
          when a.ClearingJournalEntry = '' then 'Not Cleared'
          else 'Cleared'
        end as abap.char(15) )                         as ClearingStatus
        
 }
where
  (
       a.AccountingDocumentType = 'KZ'
    or a.AccountingDocumentType = 'DZ'
    or a.AccountingDocumentType = 'VA'
    or a.AccountingDocumentType = 'CA'
    or a.AccountingDocumentType = 'CJ'
    or a.AccountingDocumentType = 'JV'
    or a.AccountingDocumentType = 'TD'
    or a.AccountingDocumentType = 'UE'
  )
  and a.ClearingJournalEntry = ''
  and a.HouseBank <> ''

