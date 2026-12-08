@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Details Cds data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CUSTOMER_DETAILS
//  as select from I_BusinessPartner as customerdata
 as select from I_Customer as customerdata
{
//  key  customerdata.BusinessPartner,
//       customerdata.BusinessPartnerFullName
 key  customerdata.Customer,
       customerdata.CustomerName
}
