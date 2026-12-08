@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Customer Help'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_CUSTOMER_VH
  as select from I_Customer

{
  key Customer     as Customer,
      CustomerName as CustomerName,
      Country      as Country,
      CityName     as CityName,
      Region       as Region,
      Language     as Language
}
