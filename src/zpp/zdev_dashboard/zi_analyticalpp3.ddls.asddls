@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Analytical-3 Dashboard Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AnalyticalPP3 as select from I_ReservationDocumentItem as reserdocitem
{
    key reserdocitem.Reservation,
    key reserdocitem.ReservationItem,
    key reserdocitem.RecordType,
    reserdocitem.Plant,
    reserdocitem.Product,
    reserdocitem.MaterialGroup,
    @Semantics.quantity.unitOfMeasure: 'BaseUnit'
    reserdocitem.ResvnItmRequiredQtyInBaseUnit,
    @Semantics.quantity.unitOfMeasure: 'BaseUnit'
    reserdocitem.ResvnItmWithdrawnQtyInBaseUnit,
    @Semantics.quantity.unitOfMeasure: 'EntryUnit'
    reserdocitem.ResvnItmRequiredQtyInEntryUnit,
    reserdocitem.EntryUnit,
    reserdocitem.BaseUnit,
    reserdocitem._Product.ProductType
}
