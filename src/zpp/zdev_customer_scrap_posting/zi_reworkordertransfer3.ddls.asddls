@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: ' ZI_REWORKORDERTRANSFER3 DATA DEFINITION'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_REWORKORDERTRANSFER3
  as select from I_InspectionLot as a
  association [0..*] to I_ProductDescription_2 as _b on _b.Product = a.Material
{
  key   a.InspectionLot,
        a.InspectionLotType,
        a.Plant,
        a.Material,
        a.MaterialDocument,
        a.InspectionLotText,
        a.ManufacturingOrder,
        a.InspectionLotQuantityUnit,
        a.MatlDocLatestPostgDate,
        @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
        a.InspLotQtyToReserves,
        _b.ProductDescription
}
where
  a.InspectionLotType = '04' and a.InspLotQtyToReserves > 0
