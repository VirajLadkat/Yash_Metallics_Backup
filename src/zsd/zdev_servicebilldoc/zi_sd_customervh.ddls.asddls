@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer VH from report data'
@Search.searchable: true
define view entity ZI_SD_CustomerVH
  as select from ZI_ServiceDeliveryData
{
      @Search.defaultSearchElement: true
      @EndUserText.label: 'Sold-to Party'
  key Customer,

      @Search.defaultSearchElement: true
      @EndUserText.label: 'Customer Name'
      CustomerName
}
group by Customer, CustomerName
