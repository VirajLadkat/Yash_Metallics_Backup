@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Capital Po Value Help'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CAPITALPOVH
  as select distinct from ZI_GRNDATA_FORMIRO
{
  key MaterialDocument,
  key MaterialDocumentYear,
      PurchaseOrder
}
where
     AccountAssignmentCategory = 'A'
  or AccountAssignmentCategory = 'P'
