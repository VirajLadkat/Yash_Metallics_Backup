@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Production Heat Order'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZR_HEAT_PRD_ORDER as select from I_ManufacturingOrder as MFO

association [0..*] to I_ProductDescription_2 as _ProductDesc2 on MFO.Product = _ProductDesc2.Product
                    and _ProductDesc2.Language = $session.system_language
{
    key MFO.ManufacturingOrder,
      MFO.ManufacturingOrderText,
      MFO.Product,
      MFO._ProductionPlant.Plant,
      MFO._ProductionPlant.PlantName,
      MFO.ManufacturingOrderType,
      _ProductDesc2.ProductDescription,
      _ProductDesc2._Product.YY1_MaterialGrade_PRD,
      _ProductDesc2
}
