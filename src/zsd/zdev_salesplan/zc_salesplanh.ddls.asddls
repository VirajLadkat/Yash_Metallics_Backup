@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Plan Header data definition'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_SALESPLANH
  as projection on ZI_SALESPLANH
{
      @EndUserText.label: 'Header ID'
  key Uuid,
      @EndUserText.label: 'Schedule No'
      Scheduleno,
      @EndUserText.label: 'Creation Date'
      Creationdate,
      @EndUserText.label: 'Customer'
      Customer,
      @EndUserText.label: 'Customer Name'
      Customername,
      @EndUserText.label: 'Reference No'
      Referenceno,
      @EndUserText.label: 'Reference Date'
      Referencedate,
      @EndUserText.label: 'Sales Type'
      Salestype,
      @EndUserText.label: 'Schedule Month'
      Schedulemonth,
      @EndUserText.label: 'Sales Plan Month'
      SalesPlanMonth,
      @EndUserText.label: 'Total Schedule Quantity'
      TotalScheduleQty,
      @EndUserText.label: 'Total Planned Quantity'
      TotalPlannedQty,
      @EndUserText.label: 'Remarks'
      Remarks,
      Createdat,
      Createdby,
      Lastchangedby,
      Lastchangedat,
      /* Associations */
      _SalesItem : redirected to composition child ZC_SALESPLANI
}
