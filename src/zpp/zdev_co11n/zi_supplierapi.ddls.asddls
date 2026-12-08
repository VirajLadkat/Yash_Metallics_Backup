@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for supplier API'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SupplierAPI as select from I_Supplier as a

{
    key a.Supplier,
    a.SupplierName
    
}
