@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for zco11 Heat No logic'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ZCO11NHEATNOLOGIC as select from I_ProductionOrderComponent as a

 left outer join I_ProductPlantBasic   as _ProductPlantBasic on  _ProductPlantBasic.Product   = a.Material
 and _ProductPlantBasic.Plant   = a.Plant


{
    key a.ProductionOrder,
    a.Reservation,
    a.ReservationItem,
    a.ProductionOrderType,
    a.MaterialComponentText,
    a.Material,
    a.Plant,
    _ProductPlantBasic.MRPResponsible,
    _ProductPlantBasic._MRPController.MRPController
}
 where  _ProductPlantBasic._MRPController.MRPController = 'HLM'
  or _ProductPlantBasic._MRPController.MRPController = 'ALM' 
