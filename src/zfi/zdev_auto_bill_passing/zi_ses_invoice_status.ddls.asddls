@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SES - active (non-reversed) invoice check'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SES_INVOICE_STATUS
  as select from    I_PurchaseOrderHistoryAPI01 as SESRow

    inner join      I_PurchaseOrderHistoryAPI01 as InvoiceRow on  InvoiceRow.PurchaseOrder             = SESRow.PurchaseOrder
                                                              and InvoiceRow.PurchaseOrderItem         = SESRow.PurchaseOrderItem
                                                              and InvoiceRow.PurchasingHistoryCategory = 'Q'
                                                              and InvoiceRow.ReferenceDocument         = SESRow.PurchasingHistoryDocument

    left outer join I_JournalEntry              as JE         on JE.OriginalReferenceDocument =  concat(
      InvoiceRow.PurchasingHistoryDocument, InvoiceRow.PurchasingHistoryDocumentYear
    )
                                                              and(
                                                                JE.IsReversed                 != 'X'
                                                                and JE.IsReversal             != 'X'
                                                              )
{
  key SESRow.PurchasingHistoryDocument            as ServiceEntrySheet,
      max( InvoiceRow.PurchasingHistoryDocument ) as InvoiceDocument,
      max( JE.AccountingDocument )                as AccountingDocument,
      count(*)                                    as NumberOfActiveInvoices
}
where
      SESRow.PurchasingHistoryCategory = '0'
  and JE.AccountingDocument            is not null
group by
  SESRow.PurchasingHistoryDocument
