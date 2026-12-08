@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_SUPPLIER_DEBIT_NOTE'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SUPPLIER_DEBIT_NOTE
  as select from I_Supplier
{
  key Supplier,
      SupplierName
}

 