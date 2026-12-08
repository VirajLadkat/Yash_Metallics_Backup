@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_ORDER cds data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ORDER
  as select from    I_ManufacturingOrder   as mord
    left outer join I_ProductDescription_2 as prd on prd.Product = mord.Product
{
  key  mord.ManufacturingOrder,
       mord.PlanningPlant,
       mord.Product,
       prd.ProductDescription,
       mord.CreationDate as OrderCreationDate,
       mord.CreationTime          as OrderCreationTime,
       mord.ManufacturingOrderType
       
}
