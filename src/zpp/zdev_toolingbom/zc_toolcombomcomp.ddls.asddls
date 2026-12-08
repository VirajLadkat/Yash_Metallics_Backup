@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tooling bom component  projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_TOOLCOMBOMCOMP
  as projection on ZI_TOOLBOMCOMP
{
      @EndUserText.label: ' Header ID'
  key Headerid,
      @EndUserText.label: 'Child ID'
  key Childid,
      @EndUserText.label: 'BOM No'
      Bomno,
      @EndUserText.label: 'Product'
      Product,
      @EndUserText.label: 'Plant'
      Plant,
      @EndUserText.label: 'Base Quantity'
      Baseqty,
      @EndUserText.label: 'Component'
      Component,
      @EndUserText.label: 'Component Description'
      Componentdesc,
      @EndUserText.label: 'Units'
      Units,
      @EndUserText.label: 'No of Inserts'
      Noofinserts,
      @EndUserText.label: 'Tool Life Cutting Edge'
      Toollifecuttingedge,
      @EndUserText.label: 'No of Cutting Edge'
      Noofcuttingedge,
      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,
      /* Associations */
      _Head : redirected to parent ZC_TOOLINGBOM
}
