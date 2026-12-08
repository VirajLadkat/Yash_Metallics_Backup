@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Entry Inward PO Item Data Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_GTENTRY_ITEM
  as projection on ZI_GTENTRY_ITEM
{
      @EndUserText.label: 'Gate Entry Number'
  key Gateentrynumber,

      @EndUserText.label: 'Purchase Order'
  key Purchaseorder,

      @EndUserText.label: 'PO Item'
  key Poitem,

      @EndUserText.label: 'Schedule Line'
  key Scheduleline,

      @EndUserText.label: 'PO Type'
      Purchaseordertype,

      @EndUserText.label: 'Material'
      Material,

      @EndUserText.label: 'Material Description'
      Materialdescription,

      @EndUserText.label: 'PO Date'
      Podate,

      @EndUserText.label: 'Quantity Unit'
      Quantityunit,

      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      @EndUserText.label: 'PO Quantity'
      Poquantity,

      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      @EndUserText.label: 'Scheduled Quantity'
      Scheduledquantity,

      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      @EndUserText.label: 'Invoice Quantity'
      Invoicequantity,

      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      @EndUserText.label: 'Balance Quantity'
      Balancequantity,

      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      @EndUserText.label: 'Received Quantity'
      Receivedquantity,

      @EndUserText.label: 'Unit Price'
      Unitprice,

      @EndUserText.label: 'Total'
      Total,

      @EndUserText.label: 'Component Issue Number'
      Componentissuenumber,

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
