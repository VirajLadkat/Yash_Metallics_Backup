@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DC Details for Gate In without PO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_DCWITHOUTPO
  as select from    I_BillingDocument        as a
    left outer join I_BillingDocumentItem    as _BillItem   on _BillItem.BillingDocument = a.BillingDocument
    left outer join I_ProductDescription_2   as _text       on  _text.Product  = _BillItem.Product
                                                            and _text.Language = $session.system_language
    left outer join I_MaterialDocumentItem_2 as _MatDocItem on  _MatDocItem.MaterialDocument     = _BillItem.ReferenceSDDocument
                                                            and _MatDocItem.MaterialDocumentItem = cast(
      substring(
        _BillItem.ReferenceSDDocumentItem, 3, 4
      )                                      as abap.numc(
                                             4
                                           )
    )
    left outer join zdt_gateentry_in         as _gatein     on _gatein.dcnumber = a.BillingDocument
    
    //added for vh both billing and MatDocument 102889
    left outer join I_Supplier               as _Supp       on _Supp.Supplier = _MatDocItem.Supplier
    association [0..1] to zdt_gateentry_in as _GateInMD on _GateInMD.dcnumber = $projection.MaterialDocument
    // end
{
  key a.BillingDocument,
  key _BillItem.BillingDocumentItem,
      a.BillingDocumentType,
       // START 102889
      a.BillingDocumentDate,
      a.YY1_VechicleNo_BDH,
       // END
      _BillItem.Product,
      _BillItem.Plant,
      _BillItem._Plant.PlantName as SupplierName,
      // START
       _Supp.SupplierName         as SubconSupplierName,
       _MatDocItem.YY1_VehiclesNoVehNo_MMI,
       //END
      _text.ProductDescription,
      _text._Product.YY1_AdditionalDescript_PRD,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      _BillItem.BillingQuantity,
      _BillItem.BillingQuantityUnit,
      _MatDocItem.MaterialDocument,
      _MatDocItem.MaterialDocumentItem,
      _MatDocItem.MaterialDocumentYear,
      _MatDocItem.PostingDate,
      _MatDocItem.GoodsMovementType,
      _MatDocItem.StorageLocation,
      _MatDocItem.Supplier
}
where
      a.BillingDocumentType         = 'JSN'
  and _MatDocItem.GoodsMovementType = '541'
  and _gatein.dcnumber              is null
  
//  //ADDED BY 102889
//   and _GateInMD.dcnumber            is null
//  // END
