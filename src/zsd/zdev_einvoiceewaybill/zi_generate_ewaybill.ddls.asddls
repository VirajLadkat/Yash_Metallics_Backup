@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Generated E-Way Bill Data (Latest Only)'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GENERATE_EWAYBILL
  as select from ZI_IRNEWAYBILL_APICALL as a
    inner join   ZI_GENEWB_RANK         as m on  m.Invoice      = a.Invoice
                                             and m.Irn          = a.Irn
                                             and m.MaxCreatedat = a.Createdat
{
  key a.Actionname,
  key a.Invoice,
      a.Irn,
      a.Postingdate as EwayBillDate,
      a.Postingtime as EwayBillTime,
      a.Ewaybillno,
      a.Ewaybillvalidtilldate,
      a.Ewaybillvalidtilltime,
      a.ModeOfTransport,
      a.VehicleType,
      a.Distance,
      a.TransportDocumentNumber,
      a.TransportDocumentDate,
      a.TransporterGSTIN,
      a.TransporterName,
      a.VehicleNumber
}
where
      a.Status     = 'S'
  and a.Actionname = 'GENERATEEWB'
