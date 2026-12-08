@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Explode BOM data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_EXPLODE_BOM_CDS
  as select from    I_MaterialBOMLink                                              as bomlink

    left outer join I_BOMComponentWithKeyDate( P_KeyDate: $session.system_date )   as compdate on  compdate.BillOfMaterialCategory = bomlink.BillOfMaterialCategory
                                                                                               and compdate.BillOfMaterial         = bomlink.BillOfMaterial
                                                                                               and compdate.BillOfMaterialVariant  = bomlink.BillOfMaterialVariant
  //    and compdate.P_KeyDate = $session.system_date

    left outer join I_BillOfMaterialWithKeyDate( P_KeyDate: $session.system_date ) as matdate  on  matdate.BillOfMaterialVariant      = bomlink.BillOfMaterialVariant
                                                                                               and matdate.BillOfMaterial             = bomlink.BillOfMaterial
                                                                                               and matdate.BillOfMaterialVariantUsage = bomlink.BillOfMaterialVariantUsage
                                                                                               and matdate.BillOfMaterialCategory     = bomlink.BillOfMaterialCategory
    left outer join I_ProductPlantBasic                                            as prd      on  prd.Plant   = bomlink.Plant
                                                                                               and prd.Product = compdate.BillOfMaterialComponent


{

  key bomlink.BillOfMaterial,
  key bomlink.BillOfMaterialVariant,
  key bomlink.Material,
  key bomlink.Plant,
  key bomlink.BillOfMaterialVariantUsage,

      matdate.BillOfMaterialStatus,
      matdate.BOMHeaderBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BOMHeaderBaseUnit'
      matdate.BOMHeaderQuantityInBaseUnit,
      compdate.BillOfMaterialComponent,
      prd.MRPResponsible, //this is mrp responsible for the component (BillOfMaterialComponent)
      prd._MRPController.MRPController,
      prd.BaseUnit

}
