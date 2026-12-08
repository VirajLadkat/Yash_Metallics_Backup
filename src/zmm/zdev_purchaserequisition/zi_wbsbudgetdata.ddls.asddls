@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for WBS Budget Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_WBSBudgetData as select from I_FinancialPlanningEntryItem
{
  key FinancialPlanningEntryItem,
  key FinancialPlanningDataPacket,
  key FinancialPlanningReqTransSqnc,
  key WBSElementInternalID,
  

  key PlanningCategory,
  CompanyCodeCurrency,
  
  @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
  AmountInCompanyCodeCurrency
}
where PlanningCategory = 'BUDGET01';
