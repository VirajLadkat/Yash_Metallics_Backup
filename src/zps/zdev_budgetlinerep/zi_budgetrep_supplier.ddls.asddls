@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BUDGET LINE REPORT CDS-4'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BudgetRep_Supplier
  as select from I_Supplier as supplier
{
  key supplier.Supplier,
      supplier.SupplierFullName
}
