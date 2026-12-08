@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Budget Report Calculations CDS Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BUDGETREPORT_CALC
  as select from    I_EnterpriseProjectElement as projwbs
//    left outer join ZI_PRAMOUNT                as pr     on pr.WBSElementInternalID = projwbs.WBSElementInternalID
//    left outer join ZI_POAMOUNT                as po     on po.WBSElementInternalID = projwbs.WBSElementInternalID
//    left outer join ZI_POACTUAL                as poact  on poact.WBSElementInternalID = projwbs.WBSElementInternalID
//    left outer join ZI_FINCPLNENTRYITEM        as finpln on  finpln.ProjectInternalID    = projwbs.ProjectInternalID
//                                                         and finpln.WBSElementInternalID = projwbs.WBSElementInternalID
//
{
  key projwbs.WBSElementInternalID

//      pr.PurReqnItemCurrency,
//      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
//      pr.PrTotalAmount,
//
//      po.DocumentCurrency,
//      @Semantics.amount.currencyCode: 'DocumentCurrency'
//      po.PoTotalAmount,
//
//      finpln.GlobalCurrency,
//      @Semantics.amount.currencyCode: 'GlobalCurrency'
//      finpln.PlanCost, //Planning Cost
//
//      @Semantics.amount.currencyCode: 'GlobalCurrency'
//      finpln.BudgetCost, //Budget Cost
//
//      (coalesce( get_numeric_value( pr.PrTotalAmount ), 0 )
//           + coalesce( get_numeric_value( po.PoTotalAmount ), 0 ) ) - coalesce( get_numeric_value( poact.GRNamount ), 0) as CommitmentCost, //Commitment Cost (Open PR + PO)
//
//      poact.PurchaseOrderQuantityUnit,
//      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
//      poact.GRNamount, //Actual (GRN) Cost
//
//      // coalesce( get_numeric_value( poact.PoActualAmount ), 0 )
//      (coalesce( get_numeric_value( pr.PrTotalAmount ), 0 )
//            + coalesce( get_numeric_value( po.PoTotalAmount ), 0 ) ) - coalesce( get_numeric_value( poact.GRNamount ), 0)
//             + coalesce( get_numeric_value( poact.GRNamount ), 0)                                                        as AssignValue, //Assign Value (Actual + Commitment)
//
//
//      coalesce( get_numeric_value( finpln.BudgetCost ), 0 )
//      //   - ( coalesce( get_numeric_value( poact.PoActualAmount ), 0 )
//            - ( coalesce( get_numeric_value( pr.PrTotalAmount ), 0 )
//            + coalesce( get_numeric_value( po.PoTotalAmount ), 0 ) )                                                          as AvailableBudget //Available Budget (Budget - Assign Value)

}
