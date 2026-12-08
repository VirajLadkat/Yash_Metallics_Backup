//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Material Details for Material Sticker Print'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_MATERIALDATA
//  as select from I_Product
//{
//  key Product,
//      _Text[Language = $session.system_language ].ProductName,
//      YY1_AdditionalDescript_PRD,
//      BaseUnit,
//      concat( _Text[Language = $session.system_language ].ProductName,
//      YY1_AdditionalDescript_PRD ) as ProductDescription
//      
//}


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Details for Material Sticker Print'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_MATERIALDATA
  as select from I_Product           as prod
    left outer join I_ProductPlantBasic as plant on prod.Product = plant.Product
{
  key prod.Product,
  key plant.Plant,
      prod._Text[ Language = $session.system_language ].ProductName,
      prod.YY1_AdditionalDescript_PRD,
      prod.BaseUnit,
      concat_with_space(prod._Text[Language = $session.system_language ].ProductName, 
                        prod.YY1_AdditionalDescript_PRD, 1) as ProductDescription,
      plant._Product.YY1_CustomerApprovedWe_PRD            as CustomerApprovedWeight,
      plant.MRPResponsible as MRPController
}
