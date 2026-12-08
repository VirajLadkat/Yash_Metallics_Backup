@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate In - Open Purchase Order Value Help'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GATEIN_PO_VH 
 as select from ZI_MM_PORTAL_03
{
  key PurchaseOrder,
      PurchaseOrderType,
      PurchaseOrderDate,
      Supplier,
      SupplierName,
      Plant,
      cast( 'NORMAL' as abap.char( 10 ) ) as POCategory
}

union select from ZI_MATDOCWITHPO_AND_TAX
{
  key PurchaseOrder,
      PurchaseOrderType,
      PurchaseOrderDate,
      Supplier_1                          as Supplier,
      SupplierName,
      Plant,
      cast( 'SUBCON' as abap.char( 10 ) ) as POCategory
}
where
      PurchaseOrder         is not initial
  and IsCompletelyDelivered <> 'X'

//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Gate In - Open Purchase Order Value Help'
//@Metadata.ignorePropagatedAnnotations: true
///* One row per open PO for the multi-PO value help in Gate Entry Inward.
//   NORMAL = PO lines read by the app from ZI_MM_PORTAL_03
//   SUBCON = subcontracting PO lines read from ZI_MATDOCWITHPO_AND_TAX
//   UNION (not UNION ALL) removes the duplicate rows per schedule line / mat. doc. */
//define view entity ZI_GATEIN_PO_VH
//  as select from ZI_MM_PORTAL_03
//{
//  key PurchaseOrder,
//      PurchaseOrderType,
//      PurchaseOrderDate,
//      Supplier,
//      SupplierName,
//      Plant,
//      cast( 'NORMAL' as abap.char( 10 ) ) as POCategory
//}
//
//union select from ZI_MATDOCWITHPO_AND_TAX
//{
//  key PurchaseOrder,
//      PurchaseOrderType,
//      PurchaseOrderDate,
//      Supplier_1                          as Supplier,
//      SupplierName,
//      Plant,
//      cast( 'SUBCON' as abap.char( 10 ) ) as POCategory
//}
//where
//      PurchaseOrder         is not initial
//  and IsCompletelyDelivered <> 'X'
