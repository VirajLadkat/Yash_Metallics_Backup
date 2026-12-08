@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'View Entity for Material Slip base'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZR_MaterialIssueSlipBase1
  as select from           I_MaterialDocumentHeader_2 as Header

    inner join             I_MaterialDocumentItem_2   as Item        on  Item.MaterialDocumentYear = Header.MaterialDocumentYear
                                                                     and Item.MaterialDocument     = Header.MaterialDocument

    left outer join        I_ProductText              as ProductText on  ProductText.Product  = Item.Material
                                                                     and ProductText.Language = $session.system_language
//
//    left outer to one join I_PurchaseOrderItemAPI01   as POItem      on  POItem.PurchaseOrder     = Item.PurchaseOrder
//                                                                     and POItem.PurchaseOrderItem = Item.PurchaseOrderItem
//                                                                     and POItem.Material  = Item.Material

      left outer to one join I_CurrentMatlValnPriceDEX  as Valn        on  Valn.Material      = Item.Material
                                                                     and Valn.ValuationArea = Item.Plant
                                                                     and Valn.Ledger        = '0L'
                                                                     and Valn.CurrencyRole  = '10'
                                                                     and (    Valn.InvtryValnSpecialStockType is null
                                                                           or Valn.InvtryValnSpecialStockType =  '' )

{
  key Item.MaterialDocumentYear,
  key Item.MaterialDocument,
  key Item.MaterialDocumentItem,

      Item.Material,
      Item.Plant,
      Item.StorageLocation,
      Item.Supplier,
      Item.Customer,
      Item.GoodsMovementType,
      Item.DebitCreditCode,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      Item.QuantityInBaseUnit,
      Item.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      Item.QuantityInEntryUnit,
      Item.EntryUnit,

      @Semantics.businessDate.at: true
      Item.PostingDate,

      Item.DocumentDate,

      Item.ReversedMaterialDocumentYear,
      Item.ReversedMaterialDocument,
      Item.ReversedMaterialDocumentItem,
      Item.GoodsRecipientName,
      Item.CostCenter,
      Item.GLAccount,
      Item.InventoryStockType,
      Item.CompanyCodeCurrency,
      Item.OrderID,
      Item.OrderItem,
      Item.GoodsMovementReasonCode,
      Item.ProfitCenter,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      Item.GdsMvtExtAmtInCoCodeCrcy,
      Item.YY1_GateEntryNumber_MMI,
      Item.YY1_VehiclesNoVehNo_MMI,

      ProductText.ProductName,
//      POItem.YY1_AdditionalDescrip1_PDI as ProductName,

      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      Valn.InventoryPrice,

      Header.CreatedByUser,
      Header.PostingDate                as PostingDate_1,
      Header.DocumentDate               as DocumentDate_1,
      Header.BillOfLading,
      Header.ReferenceDocument,
      Header.Plant                      as Plant_1,
      Header.StorageLocation            as StorageLocation_1
//      Header.MaterialDocumentHeaderText
}
