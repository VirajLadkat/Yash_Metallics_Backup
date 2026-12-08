@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Open Stock Quantity'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_OpenStockQuantity
  with parameters
    P_DisplayCurrency : nsdm_display_currency

  as select from I_StockQuantityCurrentValue_2(
      P_DisplayCurrency: $parameters.P_DisplayCurrency
  )
{
  key Product,
  key Plant,
  key StorageLocation,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      MatlWrhsStkQtyInMatlBaseUnit,
      MaterialBaseUnit
}
where ValuationAreaType = '1'
and  InventoryStockType = '01'
and   InventorySpecialStockType   = ''
