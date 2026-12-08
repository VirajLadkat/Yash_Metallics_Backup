@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Scrap Note Data Definition'
//@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PP_SCRAP_NOTE
  as select from    I_StockQuantityCurrentValue_2( P_DisplayCurrency: 'INR' ) as a
    left outer join I_Batch                                                   as _batch on  a.Batch   = _batch.Batch
                                                                                        and a.Product = _batch.Material
                                                                                        and a.Plant   = _batch.Plant
  //    left outer join I_ProductDescription_2                                    as productDesc on a.Product = productDesc.Product
  //  association [1..1] to I_Product           as _product on  a.Product = _product.Product
 
  association [0..1] to I_ProductPlantBasic as _plant on  _plant.Product = a.Product
                                                      and _plant.Plant   = a.Plant
                                                      
  association [0..1] to I_Product  as _Product   on  _Product.Product = a.Product
  
                                                       
{
  key a.Product,
  key a.Plant,
  key a.StorageLocation,
  key a.Batch,
      a.MaterialBaseUnit,
      a.Supplier,
      a.SDDocument,
      a.SDDocumentItem,
      a.WBSElementInternalID,
      a.Customer,
      a.SpecialStockIdfgStockOwner,
      a.InventoryStockType,
      a.InventorySpecialStockType,
      a.Currency,
      @Semantics.amount.currencyCode: 'stockCurrency'
      a.StockValueInCCCrcy             as stockCrncy,
      a.Currency                       as stockCurrency,
      a.Plant                          as stockPlant,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      a.MatlWrhsStkQtyInMatlBaseUnit,
      a.MatlWrhsStkQtyInMatlBaseUnit   as Quantity,
//      _plant.YY1_BunchWeight_PLT,
      _plant.YY1_CastingWeight_PLT,
      _plant._Product._Text[Language=$session.system_language].ProductName,
      _batch.Material,
      _batch.ShelfLifeExpirationDate,
      _batch.ManufactureDate,
      _batch.CreationDateTime,
      _batch.LastGoodsReceiptDate,
      _plant._Product.IsBatchManagementRequired,
      _plant.IsBatchManagementRequired as plantIsBatchManagementRequired,
      _plant.Plant                     as productPlant,
      //      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      //      _product.NetWeight  ,
      //      _product.WeightUnit
      _Product.YY1_AdditionalDescript_PRD as AdditionalDescription,
      _Product._Text.ProductName as ProductDesc
      

}
where
      a.InventoryStockType        = '01'
  and a.InventorySpecialStockType is initial
  and a.ValuationAreaType         = '1'
