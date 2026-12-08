@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Purchase Requisition Account Assignment'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_PRAccountAssignment 
  as select from I_PurReqnAcctAssgmtAPI01 
{
  key PurchaseRequisition,
  
  // 1. Point to the strictly cloud-whitelisted API view for PR items
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_PurchaseRequisitionItemAPI01', element: 'PurchaseRequisitionItem' } }]
  key PurchaseRequisitionItem, 
  
  key PurchaseReqnAcctAssgmtNumber,
  
  // 2. Use standard I_GLAccount (the universal cloud master dimension)
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_GLAccount', element: 'GLAccount' } }]
  GLAccount,
  
  // 3. Use standard I_CostCenter (the universal cloud master dimension)
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_CostCenter', element: 'CostCenter' } }]
  CostCenter,
  
  WBSElementExternalID_2 as WBSElement,
  
  // 4. Use standard I_FixedAsset (the universal cloud master dimension)
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_FixedAsset', element: 'MasterFixedAsset' } }]
  MasterFixedAsset,
  
  FixedAsset,
  
  // 5. Use standard I_InternalOrder (the universal cloud master dimension)
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_InternalOrder', element: 'InternalOrder' } }]
  OrderID,
  
  // 6. Added Functional Area with its whitelisted value help
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_FunctionalArea', element: 'FunctionalArea' } }]
  FunctionalArea,
  
  // 7. Added Controlling Area (CO Area) with its whitelisted value help
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_ControllingArea', element: 'ControllingArea' } }]
  ControllingArea
  
  
}
