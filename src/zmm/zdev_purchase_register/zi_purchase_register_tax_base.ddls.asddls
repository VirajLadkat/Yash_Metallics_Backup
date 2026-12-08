@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_PURCHASE_REGISTER_TAX_BASE'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PURCHASE_REGISTER_TAX_BASE
  as select distinct from I_OperationalAcctgDocItem     as oitem


    left outer join       I_Withholdingtaxitem          as TDS      on  TDS.CompanyCode        = oitem.CompanyCode
                                                                    and TDS.AccountingDocument = oitem.AccountingDocument
                                                                    and TDS.FiscalYear         = oitem.FiscalYear
//                                                                    and TDS.WithholdingTaxCode = oitem.WithholdingTaxCode
                                                                      and TDS.WithholdingTaxType = oitem.WithholdingTaxCode


    left outer join       I_Supplier                    as supplier on supplier.Supplier = oitem.Supplier
    left outer join       I_TaxCodeRate                 as taxrate  on  taxrate.TaxCode                     = oitem.TaxCode
                                                                    and taxrate.CndnRecordValidityStartDate = oitem.TaxRateValidityStartDate

    left outer join       I_Plant                       as plt      on plt.Plant = oitem.ProfitCenter
    left outer join       I_ProductDescription_2        as pd       on pd.Product = oitem.Product

    left outer join       I_SuplrInvcItemPurOrdRefAPI01 as sitem    on  sitem.SupplierInvoice     = oitem.OriginalReferenceDocument
                                                                    and sitem.FiscalYear          = oitem.FiscalYear
                                                                    and sitem.SupplierInvoiceItem = oitem.TaxItemAcctgDocItemRef
                                                                    and sitem.TaxCode             = oitem.TaxCode
                                                                    and sitem.Plant               = oitem.ProfitCenter

    left outer join       I_PurchaseOrderItemAPI01      as poitem   on  poitem.PurchaseOrder     = oitem.PurchasingDocument
                                                                    and poitem.PurchaseOrderItem = oitem.PurchasingDocumentItem

    left outer join       I_PurchaseOrderAPI01          as po       on po.PurchaseOrder = poitem.PurchaseOrder

    left outer join       I_PurchaseOrderHistoryAPI01   as poh      on  poh.PurchaseOrder             = poitem.PurchaseOrder
                                                                    and poh.PurchaseOrderItem         = poitem.PurchaseOrderItem
                                                                    and poh.PurchasingHistoryCategory = 'E'

    left outer join       I_GLAccountText               as gl       on  gl.GLAccount = oitem.GLAccount
                                                                    and gl.Language  = $session.system_language

    left outer join       I_MaterialDocumentItem_2      as mitem    on  mitem.Material      = poitem.Material
                                                                    and mitem.PurchaseOrder = poitem.PurchaseOrder
                                                                    and mitem.PurchaseOrder = poitem.PurchaseOrderItem

    left outer join       I_OperationalAcctgDocItem     as payitem  on  payitem.CompanyCode                = oitem.CompanyCode
                                                                    and payitem.AccountingDocument         = oitem.ClearingAccountingDocument
                                                                    and payitem.ClearingAccountingDocument = oitem.ClearingAccountingDocument
                                                                    and payitem.FiscalYear                 = oitem.FiscalYear
                                                                    and (
                                                                       payitem.AccountingDocumentType      = 'KZ'
                                                                       or payitem.AccountingDocumentType   = 'ZP'
                                                                     )

    left outer join       I_JournalEntry                as jr       on  jr.AccountingDocument = oitem.AccountingDocument
                                                                    and jr.CompanyCode        = oitem.CompanyCode
                                                                    and jr.FiscalYear         = oitem.FiscalYear

{
  key oitem.CompanyCode,
  key oitem.AccountingDocument,
  key oitem.FiscalYear,
  key oitem.AccountingDocumentItem,
      oitem.FinancialAccountType,
      oitem.OriginalReferenceDocument,
      oitem.AccountingDocumentType        as Mirodoctype,
      oitem.PostingDate                   as Mirodate,
      oitem.ClearingDate                  as paymentdate,
      oitem.DocumentDate                  as PartyBillDate,
      oitem.ProfitCenter,
      oitem.BusinessPlace,
      oitem.Product,
      pd.ProductDescription,
      poitem.PurchaseOrderItemText,
      oitem.BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      oitem.Quantity,
      oitem.ClearingAccountingDocument,
      plt.Plant,
      oitem.Supplier                      as Supplier,
      supplier.SupplierName,
      supplier.BusinessPartnerPanNumber,
      supplier.TaxNumber3,
      oitem.DocumentItemText              as Narration,
      oitem.WithholdingTaxCode            as WithholdingTaxCod_name,
      oitem.TaxItemGroup,
      oitem.TaxCode,
      oitem.TransactionTypeDetermination,
      oitem.TransactionCurrency,
      oitem.WithholdingTaxCode,
      TDS.WithholdingTaxType,
      TDS.WithholdingTaxPercent,
      taxrate.ConditionRateRatio,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      oitem.AbsoluteAmountInTransacCrcy,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      oitem.AmountInTransactionCurrency,
      oitem.GLAccount,
      gl.GLAccountLongName,
      oitem.IN_HSNOrSACCode,
      po.PurchaseOrder,
      po.PurchaseOrderType,
      poitem.PurchaseOrderItem,
      poitem.DocumentCurrency,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      poitem.NetPriceAmount,
      oitem.PurchasingDocument,
      oitem.PurchasingDocumentItem,
      poh.PostingDate,
      poh.PurchasingHistoryDocument,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      payitem.AbsoluteAmountInTransacCrcy as PaymentAmount,
      payitem.AccountingDocumentType,
      jr.DocumentReferenceID


}
where
     oitem.AccountingDocumentType = 'RE'
  or oitem.AccountingDocumentType = 'RD'
  or oitem.AccountingDocumentType = 'RS'
