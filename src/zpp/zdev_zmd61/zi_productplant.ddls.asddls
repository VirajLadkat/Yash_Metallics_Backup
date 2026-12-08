@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ProductPlant Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ProductPlant
  as select from I_ProductPlantBasic as pro
 
{
  key pro.Product,
      pro.Plant,
      pro.MRPResponsible,
      pro._Product.ProductType,
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      pro._Product.NetWeight,
      pro._Product.WeightUnit,
      pro._Text[Language = $session.system_language ].ProductDescription,
      pro.BaseUnit,
      pro._Product.YY1_MaterialGrade_PRD,
      pro._Product._YY1_MaterialGrade_PRD
}
