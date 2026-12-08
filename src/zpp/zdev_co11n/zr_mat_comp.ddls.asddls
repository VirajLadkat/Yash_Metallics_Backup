@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'material component cds or goods movement overview'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZR_MAT_COMP as select from I_ProductPlantBasic as prd
left outer join I_ProductText as prdtxt on prdtxt.Product = prd.Product
{
    key prd.Product,
    prdtxt.ProductName,
    prd.Plant,
    prd.MRPResponsible,
    prd.BaseUnit
    
}
