@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DD for scrap order product'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_SCRAPORD_PRODUCT
  as select from I_ProductPlantBasic as PlantBasic
  //
  //  association [0..1] to I_Product as _Product
  //    on $projection.Product = _Product.Product
  //
  //  association [0..1] to I_ProductText as _ProductText
  //    on  $projection.Product = _ProductText.Product
  //    and _ProductText.Language = $session.system_language

{
  key PlantBasic.Product                                                         as Product,
  key PlantBasic.Plant                                                           as Plant,

      PlantBasic._Text[ Language = $session.system_language ].ProductDescription as ProductName,
      PlantBasic._Product.YY1_MaterialGrade_PRD,
      PlantBasic.BaseUnit
}

where
     PlantBasic._Product.ProductType = 'HALB'
  or PlantBasic._Product.ProductType = 'FERT'
  or  PlantBasic._Product.ProductType = 'ZSCR'
