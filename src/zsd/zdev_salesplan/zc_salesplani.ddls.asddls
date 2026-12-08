@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SalesPlanItem Projection data definition'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_SALESPLANI
  as projection on ZI_SALESPLANI
{
      @EndUserText.label: 'Header ID'
  key Uuid,
      @EndUserText.label: 'Child ID'
  key Uuid_Child,
      @EndUserText.label: 'Serial No'
      Srno,
      @EndUserText.label: 'Material'
      Material,
      @EndUserText.label: 'Material Name'
      Materialname,
      @EndUserText.label: 'Schedule Quantity'
      Scheduleqty,
      @EndUserText.label: 'PlanQuantity'
      Planqty,
      Createdat,
      Createdby,
      Lastchangedby,
      Lastchangedat,
      /* Associations */
      _Head : redirected to parent ZC_SALESPLANH
}
