@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Documents for Gate In without PO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATDOC_GATEIN
  as select from    I_MaterialDocumentItem_2 as m
    left outer join I_ProductDescription_2   as _text   on  _text.Product  = m.Material
                                                        and _text.Language = $session.system_language
    left outer join I_Supplier               as _Supp   on  _Supp.Supplier = m.Supplier
    left outer join zdt_gateentry_in         as _gatein on  _gatein.dcnumber = m.MaterialDocument
{
  key m.MaterialDocument,
  key m.MaterialDocumentItem,
  key m.MaterialDocumentYear,
      m.PostingDate,
      m.GoodsMovementType,
      m.Material                 as Product,
      m.Plant,
      m.StorageLocation,
      m.Supplier,
      _Supp.SupplierName         as SubconSupplierName,
      _text.ProductDescription,
      _text._Product.YY1_AdditionalDescript_PRD,
      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      m.QuantityInEntryUnit,
      m.EntryUnit,
      m.YY1_VehiclesNoVehNo_MMI
}
where
  (
       m.GoodsMovementType = '941'
    or m.GoodsMovementType = '952'      // check: 945?
    or m.GoodsMovementType = '911'
    or m.GoodsMovementType = '943'
  ) and 
  m.DebitCreditCode = 'H'
//  and m.GoodsMovementIsCancelled = ''
//  and _gatein.dcnumber           is null
