//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Data definition for Purchase Requisition List'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_PurchaseRequisitionList as select from I_PurchaseRequisitionItemAPI01 as a
//{
//     key a.PurchaseRequisition,
//    key a.PurchaseRequisitionItem,
//    a.PurchaseRequisitionItemText,
//    a.Plant,
//    a.StorageLocation,
//    a.BaseUnit,
//    
//    a._PurchaseRequisition
//    
//} 

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Purchase Requisition Header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PurchaseRequisitionList
  as select from I_PurchaseRequisitionAPI01 as Header
  
//composition [0..*] of ZI_PurchaseReqnAcctAssgmt
//    as _PurchaseRequisitionItem
{
      key Header.PurchaseRequisition,
      Header.PurchaseRequisitionType,
      Header.PurReqnDescription,
//      Header.PurReqnHeaderNote,
//      Header.SourceDetermination,
//      Header.PurReqnDoOnlyValidation,


      _PurchaseRequisitionItem
}
