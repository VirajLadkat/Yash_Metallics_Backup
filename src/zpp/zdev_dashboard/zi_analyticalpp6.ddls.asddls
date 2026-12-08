@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Analytical-6 Dashboard Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AnalyticalPP6
  as select from    I_ReservationDocumentItem as reserdoc
    left outer join I_ManufacturingOrder      as mfgorder on  mfgorder.Reservation        =  reserdoc.Reservation
                                                          and mfgorder.ManufacturingOrder != ''
{
  key reserdoc.Reservation,
  key reserdoc.ReservationItem,
  key reserdoc.RecordType,
      reserdoc.Product,
      reserdoc.Plant,
      reserdoc.MatlCompRequirementDate,
      reserdoc.BaseUnit,
      reserdoc.EntryUnit,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      reserdoc.ResvnItmRequiredQtyInEntryUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      reserdoc.ResvnItmWithdrawnQtyInBaseUnit,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      reserdoc.ResvnItmWithdrawnAmtInCCCrcy,
      reserdoc.CompanyCodeCurrency,
      reserdoc.GoodsMovementType,
      reserdoc.MaterialGroup,
      reserdoc._Plant.PlantName,

      mfgorder.ManufacturingOrder,
      mfgorder.ManufacturingOrderText

}
where
  reserdoc.GoodsMovementType = '261'
