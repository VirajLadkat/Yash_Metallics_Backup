@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Entry Inward Header Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_GATEENTRY_IN
  as projection on ZI_GATEENTRY_IN
{
  @EndUserText.label: 'Gate Entry Number'
  key Gateentrynumber,

  @EndUserText.label: 'Purchase Order'
  key Purchaseorder,

      @EndUserText.label: 'Delivery Challan Number'
      Dcnumber,

      @EndUserText.label: 'Plant'
      Plant,

      @EndUserText.label: 'Supplier Name'
      Suppliername,

      @EndUserText.label: 'Gate Number'
      Gatenumber,

      @EndUserText.label: 'Shift'
      Shift,

      @EndUserText.label: 'Gate Entry Date'
      Gateentrydate,

      @EndUserText.label: 'Gate Entry Time'
      Gateentrytime,

      @EndUserText.label: 'Gate Person'
      Gateperson,

      @EndUserText.label: 'Challan Date'
      Challandate,

      @EndUserText.label: 'PUC Validity'
      Pucvalidity,

      @EndUserText.label: 'Driver Name'
      Drivername,

      @EndUserText.label: 'Transporter Name'
      Transportername,

      @EndUserText.label: 'Supplier Invoice Number'
      Supplierinvoicenumber,
      
      @EndUserText.label: 'DeliveryNote'
      DeliveryNote,

      @EndUserText.label: 'Supplier Invoice Date'
      Supplierinvoicedate,

      @EndUserText.label: 'Transporter Invoice Number'
      Transporterinvoicenumber,

      @EndUserText.label: 'Insurance Validity'
      Insurancevalidity,

      @EndUserText.label: 'Driver Mobile Number'
      Drivermobilenumber,

      @EndUserText.label: 'Vehicle Type'
      Vehicletype,

      @EndUserText.label: 'E-Way Bill Number'
      Ewaybillnumber,

      @EndUserText.label: 'E-Way Bill Date'
      Ewaybilldate,

      @EndUserText.label: 'E-Invoice Number'
      Einvoicenumber,

      @EndUserText.label: 'E-Invoice Date'
      Einvoicedate,

      @EndUserText.label: 'Mode of Transport'
      Modeoftransport,

      @EndUserText.label: 'From Destination'
      Fromdestination,

      @EndUserText.label: 'Vehicle Number'
      Vehiclenumber,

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

      /* Associations */
      _Component : redirected to composition child ZC_GTNTRY_CMPNT,
      _Item      : redirected to composition child ZC_GTENTRY_ITEM
}
