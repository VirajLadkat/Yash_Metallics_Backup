@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tooling BOM Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_TOOLINGBOM
  as projection on ZI_TOOLINGBOM
{
      @EndUserText.label: 'Header ID'
  key Headerid,
      @EndUserText.label: 'BOM No'
      Bomno,
      @EndUserText.label: 'Product'
      Product,
      @EndUserText.label: 'Product Description'
      Productdescription,
      @EndUserText.label: 'Plant'
      Plant,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,
      /* Associations */
      _BOMComponent: redirected to composition child ZC_TOOLCOMBOMCOMP
}
