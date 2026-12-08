@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SubCon EWB Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SUBCON_EWB
  as select from ZI_IRNEWAYBILL_APICALL as a
    inner join   ZI_SCGENEWB_RANK       as b on  b.Actionname   = a.Actionname
                                             and b.Invoice      = a.Invoice
                                             and b.MaxCreatedat = a.Createdat

{
  key a.Actionname,
  key a.Invoice,
      a.Ewaybillno              as SCEWayBillNo,
      a.Postingdate             as SCEWBDate,
      a.Postingtime             as SCEWBTime,
      a.Ewaybillvalidtilldate   as SCEWBValidDate,
      a.Ewaybillvalidtilltime   as SCEWBValidTime,
      a.ModeOfTransport         as SCModeOfTransport,
      a.VehicleType             as SCVehicleType,
      a.Distance                as SCDistance,
      a.TransportDocumentNumber as SCTransDocNum,
      a.TransportDocumentDate   as SCTransDocDate,
      a.TransporterGSTIN        as SCTransporterGSTIN,
      a.TransporterName         as SCTransporterName,
      a.VehicleNumber
}
where
      a.Actionname = 'GENEWAYBILL'
  and a.Status     = 'S'
