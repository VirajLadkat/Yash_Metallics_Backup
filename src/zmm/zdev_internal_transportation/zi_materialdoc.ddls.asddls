@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'view entity for material Internal transportation'
@Metadata.ignorePropagatedAnnotations: true
define view entity zi_materialdoc
  as select from    I_MaterialDocumentItem_2 as Item

    left outer join I_Product                as Mat     on Mat.Product = Item.Material

    left outer join I_ProductDescription     as MatText on  MatText.Product  = Item.Material
                                                        and MatText.Language = $session.system_language
                                                        
    left outer join ZI_INT_SAV_CBO_KEY       as Cbo     on  Cbo.doc_indicator     = 'GR'
                                                        and Cbo.document_no       = Item.MaterialDocument
                                                        and Cbo.document_year     = Item.MaterialDocumentYear
                                                        and Cbo.document_item_num = cast( Item.MaterialDocumentItem as abap.int4 )          
     
     left outer join I_Supplier   as supp on supp.Supplier = Item.YY1_Transporter_MMI
        
{
  key cast( 'GR' as abap.char(2) )                                        as DocumentIndicator,
  key Item.MaterialDocument                                               as DocumentNo,
  key Item.MaterialDocumentYear                                           as DocumentYear,
  key cast( cast( Item.MaterialDocumentItem as abap.char(4) ) as abap.numc(6) ) as DocumentItem,
      Item.Material                                                       as Material,
      cast( MatText.ProductDescription as abap.char(40) )                 as MaterialName,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      Item.QuantityInBaseUnit                                             as Quantity,
      Item.MaterialBaseUnit                                               as QuantityUnit,
      Item.YY1_VehiclesNoVehNo_MMI                                        as VehicleNo,
      Item.YY1_Transporter_MMI                                            as Supplier,
      supp.SupplierName,
      Cbo.transport_doc_no                                                as TransportDocNo,
      Cbo.created_on                                                      as TransportCreatedOn,
      cast( case when Cbo.transport_doc_no is null
                 then 'Open'
                 else 'Saved' end as abap.char(5) )                       as TransportStatus
}
where
  Item.YY1_TransportPaidByUs_MMI = 'X'
  and Item.DebitCreditCode = 'S'
