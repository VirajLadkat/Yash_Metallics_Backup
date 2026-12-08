@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BUDGET LINE REPORT CDS-6'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BudgetRep_ActualPlan
  //  as select from    I_ActualPlanJournalEntryItem as actplan
  as select from I_AccountingDocumentJournal( P_Language:'E' ) as actplan


{
key actplan.ReferenceDocument,
       actplan.AccountingDocument,
       actplan.TransactionCurrency,
       actplan.MasterFixedAsset,
       actplan.ProfitCenter,
       @Semantics.amount.currencyCode: 'transactioncurrency'
       actplan.DebitAmountInBalanceTransCrcy,
       actplan.CompanyCode,
       actplan.DebitCreditCode,
       actplan.Ledger
}
where 
actplan.DebitCreditCode = 'S'
and actplan.Ledger != '0E'

