@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Product Description'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ProductDescription as select from I_Product as product

{
    key product.Product,
    product._Text[Language = $session.system_language ].ProductName as ProductDescription,
    product.BaseUnit    
}
