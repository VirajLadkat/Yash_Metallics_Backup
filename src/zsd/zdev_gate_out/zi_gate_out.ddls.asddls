@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Out Header Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GATE_OUT
  as select from zdt_gate_out
{
  key gate_out_no        as GateOutNo,
      gate_out_date      as GateOutDate,
      challan_no         as ChallanNo,
      challan_date       as ChallanDate,
      supplier           as Supplier,
      supplier_name      as SupplierName,
      gate_person        as GatePerson,
      gate_no            as GateNo,
      out_time           as OutTime,
      vehicle_no         as VehicleNo,
      plant              as Plant,
      companycode        as Companycode,
      createdby          as Createdby,
      createdat          as Createdat,
      lastchangedby      as Lastchangedby,
      lastchangedat      as Lastchangedat,
      locallastchangedat as Locallastchangedat
}
