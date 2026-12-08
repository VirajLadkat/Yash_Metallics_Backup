@AccessControl.authorizationCheck:#NOT_REQUIRED
@EndUserText.label: 'Consumption Entity ZR_INTERNAL_SUBCON_REPORT'
@Metadata.allowExtensions: true
define root view entity ZC_INTERNAL_TRASNPORT_REPORT
  provider contract transactional_query
  as projection on ZR_INTERNAL_SUBCON_REPORT
{
  key MenUUID,
  key ItmUUID,
  key PrcUUID,
      MenoNo,
      @Consumption.filter.selectionType: #INTERVAL
      MemoDate,
      VendorName,
      Vehicleno,
      Material,
      Contractor,
      Process,
      @Aggregation.default: #MAX
      Weight,                       // per piece - not summed
      @Aggregation.default: #SUM
      IssuedQty,
      @Aggregation.default: #SUM
      Qty,
      @Aggregation.default: #SUM
      TotalWeight
}
