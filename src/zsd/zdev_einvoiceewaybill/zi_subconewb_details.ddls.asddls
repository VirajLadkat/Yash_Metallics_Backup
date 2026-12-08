@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SubCon EWB Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SUBCONEWB_DETAILS
  as select from    ZI_SUBCON_EWB        as scewb
    left outer join ZI_SUBCONEWB_CANCEL  as cscewb on  cscewb.Invoice    = scewb.Invoice
                                                   and cscewb.Ewaybillno = scewb.SCEWayBillNo
    left outer join ZI_VEHICLEUPDATE_EWB as vehupd on  vehupd.Invoice    = scewb.Invoice
                                                   and vehupd.Ewaybillno = scewb.SCEWayBillNo
{
  key scewb.Actionname,
  key scewb.Invoice,
      scewb.SCEWayBillNo,
      case
        when vehupd.VehUpdDate is not null
            then vehupd.VehUpdDate
        else scewb.SCEWBDate
      end as SCEWBDate,

      case
        when vehupd.VehUpdTime is not null
            then vehupd.VehUpdTime
        else scewb.SCEWBTime
      end as SCEWBTime,

      // Recalculated Validity Date & Time from Vehicle Update
      case
        when vehupd.ValidUptoDate is not null
            then vehupd.ValidUptoDate
        else scewb.SCEWBValidDate
      end as SCEWBValidDate,

      case
        when vehupd.ValidUptoTime is not null
            then vehupd.ValidUptoTime
        else scewb.SCEWBValidTime
      end as SCEWBValidTime,

      // Updated Mode of Transport
      case
        when vehupd.ModeOfTransport is not initial
            then vehupd.ModeOfTransport
        else scewb.SCModeOfTransport
      end as SCModeOfTransport,

      // Updated Vehicle Type
      case
        when vehupd.VehicleType is not initial
            then vehupd.VehicleType
        else scewb.SCVehicleType
      end as SCVehicleType,

      scewb.SCDistance,

      // Updated Transport Document Number & Date
      case
        when vehupd.TransportDocumentNumber is not initial
            then vehupd.TransportDocumentNumber
        else scewb.SCTransDocNum
      end as SCTransDocNum,

      case
        when vehupd.TransportDocumentDate is not null
            then vehupd.TransportDocumentDate
        else scewb.SCTransDocDate
      end as SCTransDocDate,

      scewb.SCTransporterGSTIN,
      scewb.SCTransporterName,
      case
        when vehupd.VehicleNumber is not initial
            then vehupd.VehicleNumber
        else
            scewb.VehicleNumber
      end as VehicleNumber,

      vehupd.UpdateReson,
      vehupd.UpdateRemark,

      // Cancel Details
      cscewb.SCEWBCancelDate,
      cscewb.SCEWBCancelTime,
      cscewb.SCEWBCancelCode,
      cscewb.SCEWBCancelRemark
}
