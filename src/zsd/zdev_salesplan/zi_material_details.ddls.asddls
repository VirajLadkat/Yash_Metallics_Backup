@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Details Cds data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATERIAL_DETAILS
  as select from
  // I_Product as matdata
  I_SlsMatlLstgOrExclsnRecord as matdata
  association [0..1] to I_Customer    as custdata on custdata.Customer = matdata.Customer
  association [0..*] to I_ProductText as prdtext  on prdtext.Product = matdata.Product
{
  key   matdata.Product,
        prdtext.ProductName,
        custdata.Customer


}
