@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Boring Scrap Report Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BoringReport
  as select from    I_MaterialDocumentItem_2 as matdoc

    left outer join I_Supplier               as supplier on supplier.Supplier = matdoc.Supplier

    left outer join I_Product                as product  on product.Product = matdoc.Material
{
  key matdoc.MaterialDocumentYear,
  key matdoc.MaterialDocument,
  key matdoc.MaterialDocumentItem,
      matdoc.Material,
      matdoc.Plant,
      matdoc.Supplier,
      matdoc.DebitCreditCode,
      matdoc.MaterialBaseUnit,
      @Semantics.quantity.unitOfMeasure: 'MaterialBaseUnit'
      matdoc.QuantityInBaseUnit,
      matdoc.DocumentDate,
      matdoc.PostingDate,
      matdoc.CompanyCodeCurrency,
      @Semantics.amount.currencyCode: 'CompanyCodeCurrency'
      matdoc.TotalGoodsMvtAmtInCCCrcy,
      matdoc.PurchaseOrder,
      matdoc.PurchaseOrderItem,
      matdoc.ReversedMaterialDocumentYear,
      matdoc.ReversedMaterialDocument,
      matdoc.GoodsMovementIsCancelled,
      matdoc.GoodsMovementType,

      supplier.SupplierName,

      product.YY1_AdditionalDescript_PRD,
      product.YY1_MaterialGrade_PRD,
      product.ProductGroup
}
where
  matdoc.DebitCreditCode = 'S'
