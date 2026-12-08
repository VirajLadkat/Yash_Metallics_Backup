@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BOM Explode Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BOMExplode
  as select from    I_MaterialBOMLink           as bomlink

    left outer join I_BOMComponentWithKeyDate( P_KeyDate: $session.system_date )   as bomcompkeydate on  bomcompkeydate.BillOfMaterialVariant  = bomlink.BillOfMaterialVariant
                                                                  and bomcompkeydate.BillOfMaterial         = bomlink.BillOfMaterial
                                                                  and bomcompkeydate.BillOfMaterialCategory = bomlink.BillOfMaterialCategory

    left outer join I_BillOfMaterialWithKeyDate( P_KeyDate: $session.system_date ) as bommatkeydate  on  bommatkeydate.BillOfMaterialVariant      = bomlink.BillOfMaterialVariant
                                                                  and bommatkeydate.BillOfMaterial             = bomlink.BillOfMaterial
                                                                  and bommatkeydate.BillOfMaterialVariantUsage = bomlink.BillOfMaterialVariantUsage
                                                                  and bommatkeydate.BillOfMaterialCategory     = bomlink.BillOfMaterialCategory

    left outer join I_ProductDescription_2      as proddesc       on proddesc.Product = bomlink.Material
{
  key bomlink.BillOfMaterial,
  key bomlink.BillOfMaterialVariant,
  key bomlink.Material,
  key bomlink.Plant,
  key bomlink.BillOfMaterialVariantUsage,

      //bomcompkeydate.BillOfMaterialVariant,
      bomcompkeydate.BillOfMaterialItemCategory,
      bomcompkeydate.BillOfMaterialItemNumber,
      bomcompkeydate.BillOfMaterialComponent,
      @Semantics.quantity.unitOfMeasure: 'BillOfMaterialItemUnit'
      bomcompkeydate.BillOfMaterialItemQuantity,
      bomcompkeydate.BillOfMaterialItemUnit,
      bomcompkeydate.ComponentDescription,
      bomcompkeydate.MaterialGroup,
      
      bommatkeydate.BOMAlternativeText,
      bommatkeydate.BOMHeaderText,
      bommatkeydate.BillOfMaterialStatus,
      bommatkeydate.HeaderValidityStartDate,
      bommatkeydate.HeaderValidityEndDate,
      bommatkeydate.BOMHeaderBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
      bommatkeydate.BOMHeaderQuantityInBaseUnit,
      
      proddesc.Product,
      proddesc.ProductDescription,
      proddesc._Product.ProductGroup
}
