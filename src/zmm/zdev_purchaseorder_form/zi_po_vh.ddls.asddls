@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Purchase Order VH'
@Metadata.ignorePropagatedAnnotations: true
define view entity zi_po_vh
  as select distinct from ZR_FINAL_PO_FORM as api
{
  key api.PurchaseOrder
}
