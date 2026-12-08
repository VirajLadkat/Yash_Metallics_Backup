@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Document for Gate Out'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_MATDOCFORGATEOUT
  as select from    ZI_CONMATDOC     as Item

    left outer join zdt_gateout_item as GOItem on  GOItem.challan_no = Item.MaterialDocument
                                               and GOItem.item_no    = Item.ItemNo

{
  key Item.MaterialDocument,
  key Item.ItemNo       as MaterialDocumentItem,
  key Item.MaterialDocumentYear,

      Item.PostingDate,
      Item.Supplier,
      Item.SupplierName,
      Item.Material,
      Item.ProductDescription,
      Item.Plant,
      Item.CompanyCode,

      @Semantics.quantity.unitOfMeasure: 'EntryUnit'
      Item.QuantityInEntryUnit,

      Item.EntryUnit,
      // start 102889
      Item.YY1_VehiclesNoVehNo_MMI,
      //end
      GOItem.challan_no as DebugChallanNo,
      GOItem.item_no    as DebugItemNo
}

where
  GOItem.challan_no is null
