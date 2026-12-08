@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Vehicle Update Details for E-Way Bill'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_VEHICLEUPDATE_EWB
  as select from ZI_IRNEWAYBILL_APICALL as a
    inner join   ZI_SCVEHUPD_RANK       as b on  b.Actionname   = a.Actionname
                                             and b.Invoice      = a.Invoice
                                             and b.MaxCreatedat = a.Createdat
{
  key a.Actionname,
  key a.Invoice,
      a.Ewaybillno,
      a.Postingdate           as VehUpdDate,
      a.Postingtime           as VehUpdTime,
      a.Ewaybillvalidtilldate as ValidUptoDate,
      a.Ewaybillvalidtilltime as ValidUptoTime,
      a.VehicleNumber,
      a.VehicleType,
      a.ModeOfTransport,
      a.TransportDocumentNumber,
      a.TransportDocumentDate,
      a.CancelCode            as UpdateReson,
      a.CancelRemark          as UpdateRemark
}
where
      a.Actionname = 'VEHEWB'
  and a.Status     = 'S'
