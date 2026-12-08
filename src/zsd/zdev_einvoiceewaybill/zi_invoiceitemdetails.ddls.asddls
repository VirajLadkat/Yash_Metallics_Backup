@AbapCatalog.viewEnhancementCategory: [#NONE] 
@AccessControl.authorizationCheck: #NOT_REQUIRED 
@EndUserText.label: 'Data definition for Invoice Items Details' 
@Metadata.ignorePropagatedAnnotations: true 

define view entity ZI_InvoiceItemDetails as select from I_BillingDocumentItem as a 
  left outer join I_ProductPlantBasic as b on a.Product = b.Product
                                          and a.Plant   = b.Plant
                                          
  left outer join I_BillingDocumentItemPrcgElmnt as pricingElement on pricingElement.BillingDocument = a.BillingDocument 
                                                              and pricingElement.BillingDocumentItem = a.BillingDocumentItem 
{ 
  key a.BillingDocument, 
  key a.BillingDocumentItem, 
  a.Product, 
  a.BillingDocumentItemText as ProductDescription, 
  b.ConsumptionTaxCtrlCode as HSNCode, 
  
  @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
  a.BillingQuantityInBaseUnit as BillingQuantity, 
  a.BillingQuantityUnit, 
  
  a.TransactionCurrency, 
  a.DistributionChannel,
  a.MaterialGroup,
    @Semantics.amount.currencyCode: 'TransactionCurrency'
    cast(
      case
        when a.BillingQuantityInBaseUnit <> 0
          then cast( a.NetAmount as abap.dec(23,7) )
               / cast( a.BillingQuantityInBaseUnit as abap.dec(23,7) )
               * cast( a.PriceDetnExchangeRate as abap.dec(23,7) )
        else cast( 0 as abap.dec(23,7) )
      end as abap.curr(15,2)
    ) as unitPrice,


  @Semantics.amount.currencyCode: 'TransactionCurrency'
  sum( case when pricingElement.ConditionType = 'JTC2' then pricingElement.ConditionAmount else abap.curr'0.00' end ) as OtherCharges,
 
  
   @Semantics.amount.currencyCode: 'TransactionCurrency'
  a.NetAmount as assesibleAmount,
  
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  sum( case when pricingElement.ConditionType = 'JOCG' then pricingElement.ConditionAmount else abap.curr'0.00' end ) as CGSTAmount,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  sum( case when pricingElement.ConditionType = 'JOSG' then pricingElement.ConditionAmount else abap.curr'0.00' end ) as SGSTAmount,

  @Semantics.amount.currencyCode: 'TransactionCurrency'
  sum( case when pricingElement.ConditionType = 'JOIG' then pricingElement.ConditionAmount else abap.curr'0.00' end ) as IGSTAmount,
  
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  sum( case when pricingElement.ConditionType = 'JTC2' then pricingElement.ConditionAmount else abap.curr'0.00' end ) as JTC2ConditionAmount,
  
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  sum( case when pricingElement.ConditionType = 'PPR0' then pricingElement.ConditionAmount else abap.curr'0.00' end ) as PPR0ConditionAmount,
  
  
   @Semantics.amount.currencyCode: 'TransactionCurrency'
  ( a.NetAmount + 
    sum( case when pricingElement.ConditionType = 'JOCG' then pricingElement.ConditionAmount else abap.curr'0.00' end ) +
    sum( case when pricingElement.ConditionType = 'JOSG' then pricingElement.ConditionAmount else abap.curr'0.00' end ) +
    sum( case when pricingElement.ConditionType = 'JOIG' then pricingElement.ConditionAmount else abap.curr'0.00' end )
  ) as TotalInvoiceAmount,
  
  @Semantics.amount.currencyCode: 'TransactionCurrency'
  cast( ( max( case when pricingElement.ConditionType = 'JOCG' then pricingElement.ConditionRateValue else 0.00 end ) +
          max( case when pricingElement.ConditionType = 'JOSG' then pricingElement.ConditionRateValue else 0.00 end ) +
          max( case when pricingElement.ConditionType = 'JOIG' then pricingElement.ConditionRateValue else 0.00 end )
        ) as abap.curr(15,2) ) as TotalGSTRate
  
} 
group by
  a.BillingDocument,
  a.BillingDocumentItem,
  a.Product,
  a.BillingDocumentItemText,
  b.ConsumptionTaxCtrlCode,
  a.BillingQuantityInBaseUnit,
  a.BillingQuantityUnit,
  a.TransactionCurrency,
  a.NetAmount,
  a.DistributionChannel,
   a.PriceDetnExchangeRate,
   a.MaterialGroup

