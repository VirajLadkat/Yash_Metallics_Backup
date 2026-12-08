@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'view entity ZI_BILLINGDOC_TRANSPORTATION and ZI_METERIALDOC'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_TRANSPORT_COMBINED 

  as select from ZI_BILLINGDOC_TRANSPORTATION
{
  key DocumentNo,
  // This is already NUMC(6) from your view, so we keep it as the target format
  key DocumentItem, 
      DocumentIndicator,
      Material,
      MaterialName,
      DocumentYear,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      Quantity,
      QuantityUnit,
      Supplier,
      SupplierName,
      VehicleNo,
      TransportDocNo,
      TransportCreatedOn,
      TransportStatus
}
union all
select from zi_materialdoc
{
  key DocumentNo,
  // Double-cast the NUMC(4) from zi_materialdoc to match the NUMC(6) above
  key cast( cast( DocumentItem as abap.char(4) ) as abap.numc(6) ) as DocumentItem,
      DocumentIndicator,
      Material,
      MaterialName,
      DocumentYear,
      Quantity,
      QuantityUnit,
      Supplier,
      SupplierName,
      VehicleNo,
      TransportDocNo,
      TransportCreatedOn,
      TransportStatus
}
