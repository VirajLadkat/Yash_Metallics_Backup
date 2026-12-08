@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Journal Entry Items Grouped for Billing'
define view entity ZI_HelperJournalItem 
  as select from I_JournalEntryItem
  
  
   association [0..1] to I_GLAccountText as _GLText 
    on  I_JournalEntryItem.GLAccount  = _GLText.GLAccount
    and I_JournalEntryItem.ChartOfAccounts = _GLText.ChartOfAccounts
    and _GLText.Language              = $session.system_language
    
{
  key ReferenceDocument,
  key ReferenceDocumentItem,
  max( GLAccount )        as GLAccount,
  max( _GLText.GLAccountName )               as GLAccountName

}
where Ledger                 = '0L'
  and AccountAssignmentType  = 'EO'
  and ReferenceDocumentType  = 'VBRK'
group by 
  ReferenceDocument,
  ReferenceDocumentItem
