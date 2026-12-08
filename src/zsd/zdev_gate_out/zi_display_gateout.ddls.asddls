@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Display Gate Out Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_DISPLAY_GATEOUT
  as select from zdt_gate_out
  association [0..*] to zdt_gateout_item as _Item on  _Item.gate_out_no = zdt_gate_out.gate_out_no
                                                  and _Item.challan_no  = zdt_gate_out.challan_no
{
  key gate_out_no                as GateOutNo,
  key challan_no                 as ChallanNo,
  key _Item.item_no              as ItemNo,
      gate_out_date              as GateOutDate,
      challan_date               as ChallanDate,
      supplier                   as Supplier,
      supplier_name              as SupplierName,
      gate_person                as GatePerson,
      gate_no                    as GateNo,
      out_time                   as OutTime,
      vehicle_no                 as VehicleNo,
      plant                      as Plant,
      companycode                as Companycode,
      remarks                    as Remarks,
      _Item.material             as Material,
      _Item.material_description as MaterialDescription,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      _Item.quantity             as Quantity,
      _Item.base_unit            as BaseUnit,
      _Item.createdby            as Createdby,
      _Item.createdat            as Createdat,
      _Item.lastchangedby        as Lastchangedby,
      _Item.lastchangedat        as Lastchangedat,
      _Item.locallastchangedat   as Locallastchangedat
}
