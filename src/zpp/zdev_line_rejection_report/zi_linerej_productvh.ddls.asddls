@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Line Rejection Product Value Help CDS Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LINEREJ_PRODUCTVH
  as select from I_Product as p
  association [0..1] to I_ProductDescription_2 as pd on pd.Product = p.Product
{
   key p.Product,
       p.YY1_AdditionalDescript_PRD,
       pd.ProductDescription
}
