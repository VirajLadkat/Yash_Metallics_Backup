@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Financial Planning Entry Item data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_FINCPLNENTRYITEM
  as select from    I_EnterpriseProject          as proj
    left outer join I_FinancialPlanningEntryItem as finpln on finpln.ProjectInternalID = proj.ProjectInternalID
{
  key proj.ProjectInternalID,
      finpln.WBSElementInternalID,
      finpln.GlobalCurrency,

      @Semantics.amount.currencyCode: 'GlobalCurrency'
      sum( case when finpln.PlanningCategory = 'PLN'
                then cast( finpln.AmountInGlobalCurrency as abap.curr( 23, 2 ) )
                else cast( 0 as abap.curr( 23, 2 ) )
           end ) as PlanCost,

      @Semantics.amount.currencyCode: 'GlobalCurrency'
      sum( case when finpln.PlanningCategory = 'BUDGET01'
                then cast( finpln.AmountInGlobalCurrency as abap.curr( 23, 2 ) )
                else cast( 0 as abap.curr( 23, 2 ) )
           end ) as BudgetCost,

      @Semantics.amount.currencyCode: 'GlobalCurrency'
      finpln.AmountInGlobalCurrency,

      finpln.BudgetProcess


}
group by
  proj.ProjectInternalID,
  finpln.WBSElementInternalID,
  finpln.GlobalCurrency,
  finpln.BudgetProcess,
  finpln.AmountInGlobalCurrency
