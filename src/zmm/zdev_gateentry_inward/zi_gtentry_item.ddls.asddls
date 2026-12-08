//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Gate Enrty Inward PO Item Data'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_GTENTRY_ITEM
//  as select from zdt_gtentry_item
//  association to parent ZI_GATEENTRY_IN as _Head on _Head.Gateentrynumber = $projection.Gateentrynumber
//                                                 and _Head.Purchaseorder   = $projection.Purchaseorder
//{
//  key gateentrynumber      as Gateentrynumber,
//  key poitem               as Poitem,
//  key purchaseorder        as Purchaseorder,
//      purchaseordertype    as Purchaseordertype,
//      material             as Material,
//      materialdescription  as Materialdescription,
//      podate               as Podate,
//      quantityunit         as Quantityunit,
//      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
//      poquantity           as Poquantity,
//      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
//      scheduledquantity    as Scheduledquantity,
//      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
//      invoicequantity      as Invoicequantity,
//      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
//      balancequantity      as Balancequantity,
//      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
//      receivedquantity     as Receivedquantity,
//      unitprice            as Unitprice,
//      total                as Total,
//      componentissuenumber as Componentissuenumber,
//      createdby            as Createdby,
//      createdat            as Createdat,
//      lastchangedby        as Lastchangedby,
//      lastchangedat        as Lastchangedat,
//      locallastchangedat   as Locallastchangedat,
//      _Head
//}

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Enrty Inward PO Item Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GTENTRY_ITEM
  as select from zdt_gtentry_item
  association to parent ZI_GATEENTRY_IN as _Head on  _Head.Gateentrynumber = $projection.Gateentrynumber
                                                and _Head.Purchaseorder   = $projection.Purchaseorder
{
  key gateentrynumber      as Gateentrynumber,
  key purchaseorder        as Purchaseorder,
  key poitem               as Poitem,
  key scheduleline         as Scheduleline,
      purchaseordertype    as Purchaseordertype,
      material             as Material,
      materialdescription  as Materialdescription,
      podate               as Podate,
      quantityunit         as Quantityunit,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      poquantity           as Poquantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      scheduledquantity    as Scheduledquantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      invoicequantity      as Invoicequantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      balancequantity      as Balancequantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      receivedquantity     as Receivedquantity,
      unitprice            as Unitprice,
      total                as Total,
      componentissuenumber as Componentissuenumber,
      createdby            as Createdby,
      createdat            as Createdat,
      lastchangedby        as Lastchangedby,
      lastchangedat        as Lastchangedat,
      locallastchangedat   as Locallastchangedat,
      _Head
}


