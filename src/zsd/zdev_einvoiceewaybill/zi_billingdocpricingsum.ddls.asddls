@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Pricing Element Sum for Billing Documents'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_BillingDocPricingSum
  as select from I_BillingDocumentItemPrcgElmnt as pricingElement
{
  key pricingElement.BillingDocument,

      pricingElement.TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(
        case
          when pricingElement.ConditionType = 'JOCG'
          then pricingElement.ConditionAmount
          else abap.curr'0.00'
        end
      ) as CGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(
        case
          when pricingElement.ConditionType = 'JOSG'
          then pricingElement.ConditionAmount
          else abap.curr'0.00'
        end
      ) as SGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      sum(
        case
          when pricingElement.ConditionType = 'JOIG'
          then pricingElement.ConditionAmount
          else abap.curr'0.00'
        end
      ) as IGST
}
group by
  pricingElement.BillingDocument,
  pricingElement.TransactionCurrency
