@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Scrap Transfer Product Description Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SCRAPTRANSFERTOUNRESPD
  as select from I_ProductPlantBasic as a
  //left outer join I_MRPController as mrp on
  association [0..*] to I_ProductDescription_2 as _b on _b.Product = a.Product
{
  key  a.Product,
  key  a.Plant,
       a._Product.ProductType,
       a._Product.YY1_AdditionalDescript_PRD,
       a.MRPResponsible,
       a._MRPController.MRPController,
       a._MRPController.MRPControllerName,
       a._Plant.PlantName,
       _b.ProductDescription


}
