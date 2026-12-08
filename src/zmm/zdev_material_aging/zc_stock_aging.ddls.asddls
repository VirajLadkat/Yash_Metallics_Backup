@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Stock Aging Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
@OData.applySupportedForAggregation: #FULL

define root view entity ZC_STOCK_AGING 
// provider contract transactional_query
 with parameters
    p_selectiondate : datum
as select from ZI_STOCK_AGING( p_selectiondate: $parameters.p_selectiondate )
//as projection on ZI_STOCK_AGING( p_selectiondate: $parameters.p_selectiondate )
{
    @EndUserText.label: 'Material No'
    key Product,
    
    @EndUserText.label: 'Plant'
   key Plant,
   
   @EndUserText.label: 'Storage Location'
   key StorageLocation,

   @EndUserText.label: 'Item Name'
      ProductName,
      
      @EndUserText.label: 'Material Type'
      MaterialType,
      
      @EndUserText.label: 'Base Unit'
      BaseUnit,
      
      @EndUserText.label: 'Currency'
      Currency,
      
      @EndUserText.label: 'Selection Date'
      SelectionDate,
      
      @Aggregation.default: #SUM 
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      @EndUserText.label: '<30 QTY'
      Lt30Qty,
      
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: '<30 Amount'
      Lt30Amt,
      
      @Aggregation.default: #SUM 
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      @EndUserText.label: '31 to 60 QTY'
      Bt3160Qty,
      
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: '31 to 60 Amount'
      Bt3160Amt,
      
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      @EndUserText.label: '61 to 90 QTY'
      Bt6190Qty,
      
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: '61 to 90 Amount'
      Bt6190Amt,
      
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      @EndUserText.label: '91 to 180 QTY'
      Bt91180Qty,
      
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: '91 to 180 Amount'
      Bt91180Amt,
      
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      @EndUserText.label: '181 to 365 QTY'
      Bt181365Qty,
      
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: '181 to 365 Amount'
      Bt181365Amt,
      
      @Aggregation.default: #SUM
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      @EndUserText.label: '>365 QTY'
      Gt365Qty,
      
      @Aggregation.default: #SUM
      @Semantics.amount.currencyCode: 'Currency'
      @EndUserText.label: '>365 Amount'
      Gt365Amt
}
