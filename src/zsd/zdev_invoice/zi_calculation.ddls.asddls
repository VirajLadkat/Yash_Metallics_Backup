@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SD Calculation Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_Calculation as select from I_BillingDocItemPrcgElmntBasic as prcgelmnt
{
    key prcgelmnt.BillingDocument,
    key prcgelmnt.BillingDocumentItem,
    key prcgelmnt.PricingProcedureStep,
    key prcgelmnt.PricingProcedureCounter,
    prcgelmnt.ConditionType,
    prcgelmnt.ConditionRateValue,
    prcgelmnt.ConditionRateAmount,
    prcgelmnt.TransactionCurrency,
    prcgelmnt.ConditionQuantity,
    prcgelmnt.ConditionQuantityUnit,
    prcgelmnt.ConditionCurrency,
    prcgelmnt.ConditionBaseValue,
    prcgelmnt.ConditionApplication,
    @Semantics.amount.currencyCode: 'TransactionCurrency'
    prcgelmnt.ConditionAmount
    
}
