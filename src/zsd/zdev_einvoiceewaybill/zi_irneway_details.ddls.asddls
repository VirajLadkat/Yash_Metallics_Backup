@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IRN and E-WAY Bill Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_IRNEWAY_DETAILS
  as select from    ZI_GENERATE_IRN      as irn
    left outer join ZI_CANCELIRN         as cirn on  cirn.Irn     = irn.Irn
                                                 and cirn.Invoice = irn.Invoice
    left outer join ZI_GENERATE_EWAYBILL as eway on  eway.Invoice = irn.Invoice
                                                 and eway.Irn     = irn.Irn
    left outer join ZI_CANCELEWB         as cewb on  cewb.Invoice    = irn.Invoice
                                                 and cewb.Irn        = irn.Irn
                                                 and cewb.Ewaybillno = eway.Ewaybillno
{
  key irn.Actionname,
  key irn.Invoice,
      irn.Irn,
      irn.Ackno,
      irn.AckDate,
      irn.AckTime,
      irn.Signedqrcode,
      cirn.CancelledDate,
      cirn.CancelledTime,
      cirn.CancelRemark,
      cirn.CancelCode,
      eway.Ewaybillno,
      eway.EwayBillDate,
      eway.EwayBillTime,
      eway.Ewaybillvalidtilldate,
      eway.Ewaybillvalidtilltime,
      eway.ModeOfTransport,
      eway.VehicleType,
      eway.Distance,
      eway.TransportDocumentNumber,
      eway.TransportDocumentDate,
      eway.TransporterGSTIN,
      eway.TransporterName,
      eway.VehicleNumber,
      cewb.EWBCancelCode,
      cewb.EWBCancelRemark,
      cewb.EWBCancelDate,
      cewb.EWBCancelTime
}
