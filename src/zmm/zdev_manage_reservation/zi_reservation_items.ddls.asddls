@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Reservation Items'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_Reservation_items
  as select from    I_StockQuantityCurrentValue_2(P_DisplayCurrency: 'INR') as mstock

    left outer join I_ProductDescription                                    as _ProdText on  mstock.Product     = _ProdText.Product
                                                                                         and _ProdText.Language = $session.system_language

{
  key   mstock.Plant,
  key   mstock.Product                            as Material,
        _ProdText.ProductDescription            as MaterialDescription,
        mstock.StorageLocation,
        mstock.MaterialBaseUnit                   as Quantity,
        @Semantics.quantity.unitOfMeasure: 'Quantity'
        sum(mstock.MatlWrhsStkQtyInMatlBaseUnit ) as materialstock


}
where
      mstock.InventoryStockType        = '01'
  and mstock.ValuationAreaType         = '1'
  and mstock.InventorySpecialStockType is initial
group by
  mstock. Product,
  mstock.Plant,
  mstock.MaterialBaseUnit,
  mstock.StorageLocation,
  _ProdText.ProductDescription
