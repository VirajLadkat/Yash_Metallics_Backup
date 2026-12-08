@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Frieght Charges'
@Metadata.ignorePropagatedAnnotations: true
define view entity zi_freight_charges
  as select from I_PurOrdItmPricingElementAPI01 as cond
{
  key cond.PurchaseOrder,
  key cond.PurchaseOrderItem,

      cond.ConditionCurrency,
      
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'PMP0'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Basic_charges_PMP0,
      
        @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZAG1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Agent_Charges_ZAG1,
      
         @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZAGE'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Agent_Charges_ZAGE,

      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'FVA1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as FreightCharges_FVA1,

      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZPAC'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as PackingCharges_ZPAC,

      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZPOT'
               or cond.ConditionType = 'ZAGE'
//               or cond.ConditionType = 'ZLAU'
               or cond.ConditionType = 'ZCRI'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as OtherCharges,
           
       
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZCR1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Carrier_Charges_ZCR1,
           
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZCRI'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Carrier_Charges_ZCRI,
           
      
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZFGW'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Freight_Weight_ZFGW,
           
        @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'FGW1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Freight_Weight_FGW1,
       
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'FQU1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Freight_QTY_FQU1,
       
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZFQ1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Freight_QTY_ZFQ1,
           
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZFVA'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Freight_Value_ZFVA,
           
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'FVA1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Freight_Value_FVA1,
       
      @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZLU1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as L_U_Charges_ZLU1,
       
        @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZLAU'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as L_U_Charges_ZLAU,    
           
       @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZOT1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Other_charges_ZOT1,
       
        @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZOTH'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Other_charges_ZOTH,
       
        @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZPC1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Packing_charges1_ZPC1,
        
        @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZPT1'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Port_charges_ZPT1,
          
          @Semantics.amount.currencyCode: 'ConditionCurrency'
      sum( case
             when cond.ConditionType = 'ZPOT'
             then cond.ConditionAmount
             else cast( 0 as abap.curr( 15, 2 ) )
           end ) as Port_charges_ZPOT
           
}
where
  cond.ConditionCurrency is not initial
group by
  cond.PurchaseOrder,
  cond.PurchaseOrderItem,
  cond.ConditionCurrency
