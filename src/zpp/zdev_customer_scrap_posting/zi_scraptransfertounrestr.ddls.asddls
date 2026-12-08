@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ScrapTransfertoUnrestr data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ScrapTransfertoUnrestr
  as select from zdt_usage_dec as a
  association [0..1] to I_InspectionLot as _b on _b.InspectionLot = a.inspectionlot
{
      //  key a.uiid,
      //      a.inspectionlot,
      //      a.material,
      //      a.plant,
      //      a.scrapstock,
      //      a.storagelocationblock,
      //      a.lotcreatedon,
      //      a.machiningrejection,
      //      a.castingrejection,
      //      a.foundryrejection,
      //      a.corerejection
  key a.uiid,
  key _b.InspectionLot,
      _b.InspectionLotType,
      _b.Plant,
      _b.Material,
      _b.InspectionLotQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
      _b.InspLotQtyToBlocked,
      a.foundryrejection,
      a.castingrejection,
      a.machiningrejection,
      a.scrapstoragelocation

}
where
  _b.InspLotQtyToBlocked > 0
//      a.scrapstock           is not initial
//  and a.storagelocationblock != 'REJC'
