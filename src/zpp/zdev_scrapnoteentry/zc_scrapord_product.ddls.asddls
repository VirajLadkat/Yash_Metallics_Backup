@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'DD for scrap order product'
}
define view entity ZC_SCRAPORD_PRODUCT
  as select from ZI_SCRAPORD_PRODUCT
  association [1..1] to ZI_SCRAPORD_PRODUCT as _BaseEntity on $projection.PRODUCT = _BaseEntity.PRODUCT and $projection.PLANT = _BaseEntity.PLANT
{
  @Endusertext: {
    Label: 'Product', 
    Quickinfo: 'Product'
  }
  key Product,
  @Endusertext: {
    Label: 'Plant', 
    Quickinfo: 'Plant'
  }
  key Plant,
  @Endusertext: {
    Label: 'Product Description', 
    Quickinfo: 'Product Description'
  }
  ProductName,
  _BaseEntity
}
