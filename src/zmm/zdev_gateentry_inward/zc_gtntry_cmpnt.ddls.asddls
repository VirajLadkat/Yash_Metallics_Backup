@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Entry Inward Component Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_GTNTRY_CMPNT
  as projection on ZI_GTNTRY_CMPNT
{
      @EndUserText.label: 'Index'
  key Indexno,

      @EndUserText.label: 'Gate Entry Number'
  key Gateentrynumber,

      @EndUserText.label: 'Component Code'
  key Componentcode,

      @EndUserText.label: 'Purchase Order'
      Purchaseorder,

      @EndUserText.label: 'PO Item'
      Poitem,

      @EndUserText.label: 'Component Name'
      Componentname,

      @Semantics.quantity.unitOfMeasure: 'Unitofmeasure'
      @EndUserText.label: 'Component Quantity'
      Componentquantity,

      @EndUserText.label: 'Unit of Measure'
      Unitofmeasure,

      @EndUserText.label: 'Component Issue Number'
      Componentissuenumber,

      @EndUserText.label: 'Component Issue Item'
      Componentissueitemnumber,

      @EndUserText.label: 'Created By'
      Createdby,
      @EndUserText.label: 'Created At'
      Createdat,
      @EndUserText.label: 'Last Changed By'
      Lastchangedby,
      @EndUserText.label: 'Last Changed At'
      Lastchangedat,
      @EndUserText.label: 'Local Last Changed At'
      Locallastchangedat,

      _Head : redirected to parent ZC_GATEENTRY_IN
}
