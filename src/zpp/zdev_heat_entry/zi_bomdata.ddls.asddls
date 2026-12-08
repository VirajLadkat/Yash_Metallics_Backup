//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Data definition for BOM Data'
//@Metadata.ignorePropagatedAnnotations: true
//
//define view entity ZI_BomData
//  as select from I_MaterialBOMLink as a
//
//    left outer join I_BillOfMaterialWithKeyDate(
//        P_KeyDate: $session.system_date
//    ) as b
//      on a.BillOfMaterial = b.BillOfMaterial
//      and a.BillOfMaterialVariant = b.BillOfMaterialVariant
//      and a.BillOfMaterialCategory = b.BillOfMaterialCategory
//       and a.BillOfMaterialVariantUsage = b.BillOfMaterialVariantUsage
//      
//      
//  left outer join   I_BOMComponentWithKeyDate(
//        P_KeyDate: $session.system_date
//    ) as c
//      on a.BillOfMaterial = c.BillOfMaterial
//      and a.BillOfMaterialVariant = c.BillOfMaterialVariant
//      and a.BillOfMaterialCategory = c.BillOfMaterialCategory
//{
//    key a.Material,
//    key a.BillOfMaterial,
//    key a.BillOfMaterialVariant,
//    key a.BillOfMaterialVariantUsage,
//    key a.Plant,
//    key b.BOMAlternativeText,
//    key b.BOMHeaderText,
//    key b.BillOfMaterialCategory,
//    @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
//    key b.BOMHeaderQuantityInBaseUnit as BaseQuantity,
//    key b.BOMHeaderBaseUnit,
//    
//    
//
//    @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
//    b.BOMHeaderQuantityInBaseUnit as BOMHeaderQuantityInBaseUnit
//}


@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Unique Data definition for BOM Data'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_BomData
  as select from I_MaterialBOMLink                                         as a
    inner join   I_BillOfMaterialWithKeyDate( P_KeyDate: $session.system_date ) as b on  a.BillOfMaterial            = b.BillOfMaterial
                                                                                    and a.BillOfMaterialVariant     = b.BillOfMaterialVariant
                                                                                    and a.BillOfMaterialCategory    = b.BillOfMaterialCategory
                                                                                    and a.BillOfMaterialVariantUsage = b.BillOfMaterialVariantUsage
{
  key a.Material,
  key a.BillOfMaterial,
  key a.BillOfMaterialVariant,
  key a.BillOfMaterialVariantUsage,
  key a.Plant,
  
      max(b.BOMAlternativeText)                                      as BOMAlternativeText,
      max(b.BOMHeaderText)                                           as BOMHeaderText,
      max(b.BillOfMaterialCategory)                                  as BillOfMaterialCategory,
      
      @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
      max(b.BOMHeaderQuantityInBaseUnit)                             as BaseQuantity,
      
      // Directly project the unit field without casting or aggregation functions
      b.BOMHeaderBaseUnit                                            as BOMHeaderBaseUnit,
      
      @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
      max(b.BOMHeaderQuantityInBaseUnit)                             as BOMHeaderQuantityInBaseUnit
}
group by
  a.Material,
  a.BillOfMaterial,
  a.BillOfMaterialVariant,
  a.BillOfMaterialVariantUsage,
  a.Plant,
  b.BOMHeaderBaseUnit
