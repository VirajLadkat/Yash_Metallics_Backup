@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Subcontracting PR Items without Account Assignment'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_SubcontractingPRItems
  as select from I_PurchaseRequisitionItemAPI01
{
  key PurchaseRequisition,
  key PurchaseRequisitionItem,
      PurchaseRequisitionType,
      Material,
      MaterialGroup,
      BaseUnit,
      Plant,
      StorageLocation,
      PurchasingGroup,
      PurchasingOrganization,
      RequisitionerName,
      PurchasingDocumentItemCategory,
      AccountAssignmentCategory
}
where
      PurchasingDocumentItemCategory = '3'
  and AccountAssignmentCategory      = ''
