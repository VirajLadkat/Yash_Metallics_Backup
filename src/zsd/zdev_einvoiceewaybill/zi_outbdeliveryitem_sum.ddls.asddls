@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Item Details Sum'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OUTBDELIVERYITEM_SUM
  as select from ZI_OUTBDELIVERYITEM_DATA
{
  key OutboundDelivery,
      Plant,
      AddressID,
      CompanyCode,
      sum( NetItemPrice ) as TotalItemPrice,
      sum( CGSTAmount )   as TotalCGSTAmount,
      sum( SGSTAmount )   as TotalSGSTAmount,
      sum( IGSTAmount )   as TotalIGSTAmount,
      max( TaxRate )      as TaxRate
}
group by
  OutboundDelivery,
  Plant,
  CompanyCode,
  AddressID
