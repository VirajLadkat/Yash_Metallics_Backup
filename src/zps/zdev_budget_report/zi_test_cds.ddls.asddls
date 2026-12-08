@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'test cds data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_Test_cds
  as select from I_EnterpriseProjectElement as projwbs 
{
  key projwbs.ProjectElement,
      projwbs.ProjectElementDescription,
      projwbs.ProjectInternalID,
      projwbs.WBSElementInternalID,
      projwbs.CompanyCode
}


//  as select from    I_PurchaseOrderHistoryAPI01    as pohist
//    left outer join I_PurOrdAccountAssignmentAPI01 as po on  po.PurchaseOrder           = pohist.PurchaseOrder
//                                                         and po.PurchaseOrderItem       = pohist.PurchaseOrderItem
//                                                         and po.AccountAssignmentNumber = pohist.AccountAssignmentNumber
//{
//  key   pohist.PurchaseOrder,
//  key   po.WBSElementInternalID,
//        pohist.CompanyCodeCurrency,
//
//
//        @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
//        sum ( pohist.PurOrdAmountInCompanyCodeCrcy ) as PoActualAmount
//
//}
//group by
//  pohist.PurchaseOrder,
//  po.WBSElementInternalID,
//  pohist.CompanyCodeCurrency
