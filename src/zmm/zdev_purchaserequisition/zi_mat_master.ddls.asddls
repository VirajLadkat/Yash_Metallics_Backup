@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Material Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_Mat_Master as select from  I_ProductPlantBasic as a

    left outer join I_ProductValuationBasic as b
              on b.Product = a.Product
              and b.ValuationArea = a.Plant
{
    key a.Product,
    key a.Plant,
        a.PurchasingGroup,
        a.PlannedDeliveryDurationInDays,
        b.Currency,
        @Semantics.amount.currencyCode: 'Currency'
//        b.MovingAveragePrice,
     
               // Conditional Price Logic with typed currency literal
          case b.InventoryValuationProcedure
            when 'S' then b.StandardPrice
            when 'V' then b.MovingAveragePrice
            else abap.curr'0.00'
          end as MovingAveragePrice,

        a._Product.ProductType,
        a._Product.BaseUnit,
        a._Product.ProductGroup,
        a._Product._BaseUnitOfMeasure.UnitOfMeasureISOCode,
        a._Text.ProductDescription,
        a._Product.YY1_AdditionalDescript_PRD as AdditionalDescription
          
   
        
   
}
