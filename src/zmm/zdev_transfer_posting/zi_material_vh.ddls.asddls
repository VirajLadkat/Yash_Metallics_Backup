@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Value Help'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATERIAL_VH
  as select from I_MaterialStock_2 as a
  association [0..1] to I_ProductDescription_2 as _prdText on  _prdText.Product  = a.Material
                                                           and _prdText.Language = $session.system_language
{
  key a.Material,
  key a.Plant,
  key a.StorageLocation,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      sum(a.MatlWrhsStkQtyInMatlBaseUnit)         as Stock,
      a.MaterialBaseUnit,
      max(_prdText.ProductDescription)            as ProductDescription,
      max(a._Plant.PlantName)                     as PlantName,
      max(a._StorageLocation.StorageLocationName) as StorageLocationName
}
where
      a.InventorySpecialStockType    is initial
  and a.InventoryStockType           =  '01'
  and a.MatlWrhsStkQtyInMatlBaseUnit != 0
group by
  a.Material,
  a.Plant,
  a.StorageLocation,
  a.MaterialBaseUnit
