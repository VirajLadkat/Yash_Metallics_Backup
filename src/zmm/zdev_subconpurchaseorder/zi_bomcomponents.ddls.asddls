@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for BOM Components'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_BOMCOMPONENTS

  as select from I_MaterialBOMLink as BOMLink

    left outer join I_BOMComponentWithKeyDate(
        P_KeyDate: $session.system_date
    ) as BOMComp

      on  BOMComp.BillOfMaterialVariant = BOMLink.BillOfMaterialVariant
      and BOMComp.BillOfMaterial         = BOMLink.BillOfMaterial
      and BOMComp.BillOfMaterialCategory = BOMLink.BillOfMaterialCategory

    left outer join I_BillOfMaterialWithKeyDate(
        P_KeyDate: $session.system_date
    ) as BOMHeader

      on  BOMHeader.BillOfMaterialVariant      = BOMLink.BillOfMaterialVariant
      and BOMHeader.BillOfMaterial             = BOMLink.BillOfMaterial
      and BOMHeader.BillOfMaterialVariantUsage = BOMLink.BillOfMaterialVariantUsage
      and BOMHeader.BillOfMaterialCategory     = BOMLink.BillOfMaterialCategory

    left outer join I_ProductDescription as ProductDesc

      on  ProductDesc.Product  = BOMComp.BillOfMaterialComponent
      and ProductDesc.Language = $session.system_language

{
    key BOMLink.BillOfMaterial,
    key BOMLink.BillOfMaterialVariant,
    key BOMComp.BillOfMaterialItemNumber,

    BOMLink.Material,
    BOMLink.Plant,
    BOMLink.BillOfMaterialVariantUsage,

    cast(
        BOMHeader.BOMHeaderQuantityInBaseUnit
        as abap.dec(13,3)
    ) as BOMHeaderQuantityInBaseUnit,

    BOMHeader.BOMHeaderBaseUnit,

    BOMComp.BillOfMaterialItemCategory,
    BOMComp.BillOfMaterialComponent,

    cast(
        BOMComp.BillOfMaterialItemQuantity
        as abap.dec(13,3)
    ) as BillOfMaterialItemQuantity,

    BOMComp.BillOfMaterialItemUnit,
    BOMComp.MaterialGroup,

    ProductDesc.ProductDescription as ComponentDescription

}

where BOMLink.BillOfMaterialVariant = '01'
