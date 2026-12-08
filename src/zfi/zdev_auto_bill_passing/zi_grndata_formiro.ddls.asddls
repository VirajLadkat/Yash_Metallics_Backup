@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GRN data for MIRO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GRNDATA_FORMIRO
  as select from    I_MaterialDocumentItem_2     as Item

    left outer join I_PurchaseOrderItemAPI01     as PoItem     on  Item.PurchaseOrder     = PoItem.PurchaseOrder
                                                               and Item.PurchaseOrderItem = PoItem.PurchaseOrderItem

    left outer join I_PurchaseOrderHistoryAPI01  as PoHistory  on  PoHistory.PurchaseOrder                 = Item.PurchaseOrder
                                                               and PoHistory.PurchaseOrderItem             = Item.PurchaseOrderItem
                                                               and PoHistory.PurchasingHistoryDocumentYear = Item.MaterialDocumentYear
                                                               and PoHistory.PurchasingHistoryCategory     = 'Q'
                                                               and PoHistory.PurchasingHistoryDocument     = Item.YY1_SupplierInvoice_MMI
                                                               and PoHistory.ReferenceDocument             = Item.MaterialDocument
                                                               and PoHistory.ReferenceDocumentFiscalYear   = Item.MaterialDocumentYear

    left outer join I_JournalEntry               as JE         on JE.OriginalReferenceDocument =  concat(
      PoHistory.PurchasingHistoryDocument, PoHistory.PurchasingHistoryDocumentYear
    )
                                                               and(
                                                                 JE.IsReversed                 != 'X'
                                                                 and JE.IsReversal             != 'X'
                                                               )

    left outer join I_ProductPlantBasic          as _plant     on  _plant.Plant   = Item.Plant
                                                               and _plant.Product = Item.Material

    left outer join I_ServiceEntrySheetAPI01     as _SEHeader  on  _SEHeader.MaterialDocument     = Item.MaterialDocument
                                                               and _SEHeader.MaterialDocumentYear = Item.MaterialDocumentYear
                                                               and _SEHeader.PurchaseOrder        = Item.PurchaseOrder

    left outer join ZI_SES_INVOICE_STATUS        as SESInvoice on SESInvoice.ServiceEntrySheet = _SEHeader.ServiceEntrySheet

    left outer join I_ServiceEntrySheetItemAPI01 as _SEItem    on  _SEItem.ServiceEntrySheet = _SEHeader.ServiceEntrySheet
                                                               and _SEItem.PurchaseOrder     = Item.PurchaseOrder
                                                               and _SEItem.PurchaseOrderItem = Item.PurchaseOrderItem


  association [0..*] to I_TaxCodeRate as _CGSTRate on  _CGSTRate.TaxCode          = PoItem.TaxCode
                                                   and _CGSTRate.VATConditionType = 'JICG'

  association [0..*] to I_TaxCodeRate as _SGSTRate on  _SGSTRate.TaxCode          = PoItem.TaxCode
                                                   and _SGSTRate.VATConditionType = 'JISG'

  association [0..*] to I_TaxCodeRate as _IGSTRate on  _IGSTRate.TaxCode          = PoItem.TaxCode
                                                   and _IGSTRate.VATConditionType = 'JIIG'
{
  key Item.MaterialDocument,
  key Item.MaterialDocumentItem,
  key Item.MaterialDocumentYear,
      Item.PurchaseOrder,
      Item.PurchaseOrderItem,
      Item.GoodsMovementType,
      Item.Supplier,
      Item.CompanyCode,
      Item._Supplier.SupplierName,
      Item._Supplier.TaxNumber3,
      Item.YY1_SupplierInvoice_MMI                                              as ReferenceDocument,
      Item.DocumentDate,
      Item.PostingDate,
      cast( case
        when Item.YY1_SupplierInvoiceAmo_MMI is initial then '0'
        else Item.YY1_SupplierInvoiceAmo_MMI
      end as abap.dec(13,3) )                                                   as SupplierInvoiceAmount,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      Item.TotalGoodsMvtAmtInCCCrcy,
      Item.CompanyCodeCurrency,
      PoItem.TaxCode,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      PoItem.NetPriceAmount,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      PoItem.GrossAmount,
      PoItem.DocumentCurrency,
      PoItem.AccountAssignmentCategory,
      cast(
      ( _CGSTRate.ConditionRateRatio * cast( case
          when Item.YY1_SupplierInvoiceAmo_MMI is initial
            then cast( Item.TotalGoodsMvtAmtInCCCrcy as abap.dec(13,3))
          else cast( Item.YY1_SupplierInvoiceAmo_MMI as abap.dec(13,3) )
      end as abap.dec(13,3) ) )
        / 100 as abap.dec(13,3) )                                               as CGSTAmount,

      cast(
        ( _SGSTRate.ConditionRateRatio *  cast( case
          when Item.YY1_SupplierInvoiceAmo_MMI is initial
            then cast( Item.TotalGoodsMvtAmtInCCCrcy as abap.dec(13,3))
          else cast( Item.YY1_SupplierInvoiceAmo_MMI as abap.dec(13,3) )
      end as abap.dec(13,3) ) )
        / 100 as abap.dec(13,3) )                                               as SGSTAmount,

      cast(
        ( _IGSTRate.ConditionRateRatio * cast( case
          when Item.YY1_SupplierInvoiceAmo_MMI is initial
            then cast( Item.TotalGoodsMvtAmtInCCCrcy as abap.dec(13,3))
          else cast( Item.YY1_SupplierInvoiceAmo_MMI as abap.dec(13,3) )
      end as abap.dec(13,3) ) )
        / 100 as abap.dec(13,3) )                                               as IGSTAmount,

      Item.YY1_SupplierInvoiceAmo_MMI                                           as ActualGrossAmount,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      Item.QuantityInEntryUnit,
      cast(
            cast( Item.QuantityInEntryUnit as abap.dec(13,3) ) *
            cast( PoItem.NetPriceAmount as abap.dec(23,3) ) as abap.dec(23,3) ) as SupplierInvoiceItemAmount,
      Item.EntryUnit,
      Item.Plant,
      Item.StorageLocation,
      case when _plant.ConsumptionTaxCtrlCode is null or _plant.ConsumptionTaxCtrlCode is initial
        then PoItem.BR_NCM
        else _plant.ConsumptionTaxCtrlCode
      end                                                                       as HSNCode,
      PoHistory.PurchasingHistoryDocument,
      PoHistory.PurchasingHistoryDocumentItem,
      JE.AccountingDocument,
      JE.IsReversed,
      JE.IsReversal,
      PoItem._PurchaseOrder.PaymentTerms,
      _SEHeader.ServiceEntrySheet,
      _SEHeader.ServiceEntrySheetName,
      _SEItem.ServiceEntrySheetItem
}
where
          Item.GoodsMovementIsCancelled != 'X'
  and     Item.ReversedMaterialDocument is initial
  and     JE.AccountingDocument         is null
  and     SESInvoice.ServiceEntrySheet  is null
  and(
    (
          Item.GoodsMovementType        =  '101'
      and Item.PurchaseOrder            is not initial
    )
  )
