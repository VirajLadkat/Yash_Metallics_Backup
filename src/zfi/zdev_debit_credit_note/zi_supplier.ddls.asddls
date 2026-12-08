@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_SUPPLIER unused CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SUPPLIER
  as select from I_Supplier
{
  key Supplier,
      SupplierName
}
