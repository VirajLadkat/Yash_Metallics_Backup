@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate In qty waiting for GRN (per PO schedule line)'
@Metadata.ignorePropagatedAnnotations: true
/* Quantity that is already gated in but whose GRN is NOT posted yet.
   Gate In shows:  Open = Sched. Qty - GR Qty - PendingQty
   - Gate in 10 of 100            -> Pending 10 -> Gate In shows 90
   - GRN posted for that entry (5) -> entry no longer pending, GR = 5 -> Gate In shows 95
   A GRN counts only if it is active (not cancelled / not a reversal document). */
define view entity ZI_GATEIN_PENDING_QTY
  as select from    zdt_gtentry_item         as i
    left outer join I_MaterialDocumentItem_2 as m on  m.YY1_GateEntryNumber_MMI  = i.gateentrynumber
                                                  and m.PurchaseOrder            = i.purchaseorder
                                                  and m.PurchaseOrderItem        = i.poitem
                                                  and m.GoodsMovementIsCancelled = ''
                                                  and m.ReversedMaterialDocument = ''
{
  key i.purchaseorder                                   as PurchaseOrder,
  key i.poitem                                          as PurchaseOrderItem,
  key i.scheduleline                                    as ScheduleLine,
      sum( cast( i.invoicequantity as abap.dec(15,3) ) ) as PendingQty
}
where
      m.MaterialDocument is null           // no active GRN for this gate entry line yet
  and i.purchaseorder    is not initial    // With PO only
group by
  i.purchaseorder,
  i.poitem,
  i.scheduleline
