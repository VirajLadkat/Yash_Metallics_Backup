@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'IRN and E-WAY Bill API call Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_IRNEWAYBILL_APICALL
  as select from zdt_irn_ewaybill
{
  key inv_uuid                as InvUuid,
  key actionname              as Actionname,
  key invoice                 as Invoice,
  key status                  as Status,
      irn                     as Irn,
      ackno                   as Ackno,
      postingdate             as Postingdate,
      postingtime             as Postingtime,
      signedinvoice           as Signedinvoice,
      signedqrcode            as Signedqrcode,
      ewaybillno              as Ewaybillno,
      ewaybillvalidtilldate   as Ewaybillvalidtilldate,
      ewaybillvalidtilltime   as Ewaybillvalidtilltime,
      modeoftransport         as ModeOfTransport,
      vehicletype             as VehicleType,
      vehiclenumber           as VehicleNumber,
      distance                as Distance,
      transportdocumentnumber as TransportDocumentNumber,
      transportdocumentdate   as TransportDocumentDate,
      transportergstin        as TransporterGSTIN,
      transporter             as TransporterName,
      cancelcode              as CancelCode,
      cancelremark            as CancelRemark,
      requestjson             as Requestjson,
      responsejson            as Responsejson,
      actiondescription       as Actiondescription,
      createdat               as Createdat,
      createdby               as Createdby,
      lastchangedat           as Lastchangedat,
      lastchangedby           as Lastchangedby,
      locallastchangedat      as Locallastchangedat
}
