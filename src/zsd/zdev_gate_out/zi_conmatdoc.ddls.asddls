@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Consumable Material Document'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CONMATDOC
  as select from I_MaterialDocumentItem_2 as Item
  association [0..1] to I_MaterialDocumentItem_2 as _Reversal on  _Reversal.ReversedMaterialDocument     = Item.MaterialDocument
                                                              and _Reversal.ReversedMaterialDocumentYear = Item.MaterialDocumentYear
                                                              and _Reversal.ReversedMaterialDocumentItem = Item.MaterialDocumentItem
                                                              and (
                                                                 (
                                                                   Item.GoodsMovementType                = '911'
                                                                   and _Reversal.GoodsMovementType       = '912'
                                                                 )
                                                                 or(
                                                                   Item.GoodsMovementType                = '941'
                                                                   and _Reversal.GoodsMovementType       = '942'
                                                                 )
                                                                 or(
                                                                   Item.GoodsMovementType                = '943'
                                                                   and _Reversal.GoodsMovementType       = '944'
                                                                 )
                                                                 or(
                                                                   Item.GoodsMovementType                = '945'
                                                                   and _Reversal.GoodsMovementType       = '946'
                                                                 )
                                                               )
  association [0..1] to I_ProductDescription_2   as _desc     on  _desc.Product  = Item.Material
                                                              and _desc.Language = $session.system_language
{
  key MaterialDocument,
  key cast( concat( '00', cast( Item.MaterialDocumentItem as abap.char( 4 ) ) ) as abap.numc( 6 ) ) as ItemNo,
  key MaterialDocumentYear,
      PostingDate,
      Supplier,
      _Supplier.SupplierName,
      Material,
      _desc.ProductDescription,
      Plant,
      CompanyCode,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      QuantityInEntryUnit,
      EntryUnit,
      // start 102889
      Item.YY1_VehiclesNoVehNo_MMI,
      // end
      Item.ReversedMaterialDocument,
      Item.ReversedMaterialDocumentItem,
      Item.ReversedMaterialDocumentYear,
      Item.GoodsMovementIsCancelled,
      _Reversal.MaterialDocument as RevMatDoc,
      _Reversal.MaterialDocumentItem as RevMatDocItem
}
where
  (
       Item.GoodsMovementType     = '911'
    or Item.GoodsMovementType     = '941'
    or Item.GoodsMovementType     = '943'
//  or Item.GoodsMovementType     = '945'
    or Item.GoodsMovementType     = '952'
  )
  and  Item.StorageLocation       is not initial
  //  and  Item.GoodsMovementIsCancelled is initial
  and  _Reversal.MaterialDocument is null
