@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Stock Aging Interface View'
//@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_STOCK_AGING
with parameters
    p_selectiondate : abap.dats
 as select from ZI_STOCK_AGING_BASE( p_selectiondate: $parameters.p_selectiondate )

{
    key Product,
    key Plant,
    key StorageLocation,
    
        ProductName,
        MaterialType,
        BaseUnit,
        Currency,
        SelectionDate,
     
//  0 to 30    
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast( case when DaysAging between 0 and 30
           then StockQty else 0 end
      as abap.quan( 13, 3 ) )          as Lt30Qty,
      
@Semantics.amount.currencyCode: 'Currency'
cast( case when DaysAging between 0 and 30
           then StockQty * UnitPrice else 0 end
      as abap.curr( 23, 2 ) )          as Lt30Amt,

//@Semantics.amount.currencyCode: 'Currency'
//cast( case when DaysAging between 0 and 30
//           then cast( StockQty as abap.dec( 13, 3 ) ) * cast( UnitPrice as abap.dec( 13, 2 ) )
//           else 0 end
//      as abap.dec( 23, 2 ) )          as Lt30Amt,
      
// 31 to 60    
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast( case when DaysAging between 31 and 60
           then StockQty else 0 end
      as abap.quan( 13, 3 ) )          as Bt3160Qty, 

@Semantics.amount.currencyCode: 'Currency'
cast( case when DaysAging between 31 and 60
           then StockQty * UnitPrice else 0 end
      as abap.curr( 23, 2 ) )          as Bt3160Amt,

// 61 to 90  
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast( case when DaysAging between 61 and 90
           then StockQty else 0 end
      as abap.quan( 13, 3 ) )          as Bt6190Qty,

@Semantics.amount.currencyCode: 'Currency'
cast( case when DaysAging between 61 and 90
           then StockQty * UnitPrice else 0 end
      as abap.curr( 23, 2 ) )          as Bt6190Amt,

// 91 to 180  
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast( case when DaysAging between 91 and 180
           then StockQty else 0 end
      as abap.quan( 13, 3 ) )          as Bt91180Qty,

@Semantics.amount.currencyCode: 'Currency'
cast( case when DaysAging between 91 and 180
           then StockQty * UnitPrice else 0 end
      as abap.curr( 23, 2 ) )          as Bt91180Amt,

// 181 to 365 
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast( case when DaysAging between 181 and 365
           then StockQty else 0 end
      as abap.quan( 13, 3 ) )          as Bt181365Qty,


@Semantics.amount.currencyCode: 'Currency'
cast( case when DaysAging between 181 and 365
           then StockQty * UnitPrice else 0 end
      as abap.curr( 23, 2 ) )          as Bt181365Amt,

// more than 365
@Semantics.quantity.unitOfMeasure: 'BaseUnit'
cast( case when DaysAging > 365
           then StockQty else 0 end
      as abap.quan( 13, 3 ) )          as Gt365Qty,

@Semantics.amount.currencyCode: 'Currency'
cast( case when DaysAging > 365
           then StockQty * UnitPrice else 0 end
      as abap.curr( 23, 2 ) )          as Gt365Amt
           
           
}
