@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Supplier Name Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SUPPLIERNAME
  as select from I_Supplier
{
  key Supplier,
      SupplierName
}
