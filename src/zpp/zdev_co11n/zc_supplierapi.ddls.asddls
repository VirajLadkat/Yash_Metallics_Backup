@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: 'Data definition for supplier API'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SUPPLIERAPI
  provider contract TRANSACTIONAL_QUERY
  as projection on ZI_SUPPLIERAPI
  association [1..1] to ZI_SUPPLIERAPI as _BaseEntity on $projection.SUPPLIER = _BaseEntity.SUPPLIER
{
  @Endusertext: {
    Label: 'Supplier', 
    Quickinfo: 'Account Number of Supplier'
  }
  key Supplier,
  @Endusertext: {
    Label: 'Name of Supplier', 
    Quickinfo: 'Name of Supplier'
  }
  SupplierName,
  _BaseEntity
}
