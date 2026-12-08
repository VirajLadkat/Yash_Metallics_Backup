@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Stock Aging Base'
//@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_STOCK_AGING_BASE 
    with parameters
    p_selectiondate : abap.dats
    as select from I_ProductPlantBasic as Basic

    inner join   I_ProductText as Text
    on  Text.Product  = Basic.Product
    and Text.Language = $session.system_language
    
    inner join   I_Product as Prod
    on  Prod.Product = Basic.Product
    
    left outer join I_ProductValuationBasic as Val
    on  Val.Product       = Basic.Product
    and Val.ValuationArea = Basic.Plant
    and Val.ValuationType = ''
    
    inner join   ZI_STOCK_QTY_AGG( p_selectiondate: $parameters.p_selectiondate ) as Qty
    on  Qty.Product = Basic.Product
    and Qty.Plant   = Basic.Plant

    left outer join ZI_STOCK_LATESTPOST( p_selectiondate: $parameters.p_selectiondate ) as Post
    on  Post.Product         = Basic.Product
    and Post.Plant           = Basic.Plant
    and Post.StorageLocation = Qty.StorageLocation   

{
      key Basic.Product,
      key Basic.Plant,
      key Qty.StorageLocation,

      Text.ProductName          as ProductName,
      Prod.ProductType          as MaterialType,
      Post.MaterialBaseUnit     as BaseUnit,
      $parameters.p_selectiondate as SelectionDate,
         
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      Qty.StockQty              as StockQty,

      dats_days_between( Post.LatestPostingDate,
                          $parameters.p_selectiondate ) as DaysAging,
                          
      Val.Currency                as Currency,

//    @Semantics.amount.currencyCode: 'Currency'
      case Val.InventoryValuationProcedure
      when 'S' then cast( Val.StandardPrice      as abap.dec( 13, 2 ) )
      when 'V' then cast( Val.MovingAveragePrice as abap.dec( 13, 2 ) )
      else          cast( 0                      as abap.dec( 13, 2 ) )
      end                          as UnitPrice
}
