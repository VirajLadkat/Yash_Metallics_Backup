@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Delivery VH from report data'
@Search.searchable: true
define view entity ZI_SD_DeliveryVH
  as select from ZI_ServiceDeliveryData
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Outbound Delivery'
  key OutboundDelivery
}
group by OutboundDelivery
