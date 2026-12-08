@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'view entity for BillingDocument Internal transportation'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BILLINGDOC_TRANSPORTATION
  as select from I_BillingDocument as Bill

  inner join I_BillingDocumentItem as BillItem
    on BillItem.BillingDocument = Bill.BillingDocument

  left outer join I_Product as Mat
    on Mat.Product = BillItem.Product
    
   left outer join I_ProductDescription as MatText
    on  MatText.Product  = BillItem.Product
    and MatText.Language = $session.system_language
//    
    left outer join ZI_INT_SAV_CBO_KEY as Cbo
      on  Cbo.doc_indicator     = 'IV'
      and Cbo.document_no    = BillItem.BillingDocument
      and Cbo.document_item_num = cast( BillItem.BillingDocumentItem as abap.int4 )
      
     left outer join I_Supplier as supp on supp.Supplier = Bill.YY1_DomesticTrans_BDH
{
  key cast( 'IV' as abap.char(2) )                          as DocumentIndicator,
  key BillItem.BillingDocument                              as DocumentNo,
  key Bill.FiscalYear                                       as DocumentYear,
  key cast( BillItem.BillingDocumentItem as abap.numc(6) )  as DocumentItem,
      Bill.YY1_DomesticTrans_BDH                            as Supplier,
      supp.SupplierName,                                     
      Bill.YY1_VechicleNo_BDH                               as VehicleNo,
      BillItem.Product                                      as Material,
      cast( MatText.ProductDescription as abap.char(40) )   as MaterialName,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      BillItem.BillingQuantity                              as Quantity,
      BillItem.BillingQuantityUnit                          as QuantityUnit,
      Cbo.transport_doc_no                                  as TransportDocNo,
      Cbo.created_on                                        as TransportCreatedOn,
      cast( case when Cbo.transport_doc_no is null
                 then 'Open'
                 else 'Saved' end as abap.char(5) )         as TransportStatus
}
where Bill.YY1_IsTransportPaidByU_BDH = 'X'

