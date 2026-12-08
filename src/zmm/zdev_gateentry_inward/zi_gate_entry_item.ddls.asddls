@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for Gate Entry Item'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_GATE_ENTRY_ITEM
  as select from    zdt_gtentry_item         as base
    inner join      zdt_gateentry_in         as head      on  head.gateentrynumber = base.gateentrynumber
                                                          and head.purchaseorder   = base.purchaseorder
    left outer join I_PurchaseOrderItemAPI01 as POitem    on  base.purchaseorder = POitem.PurchaseOrder
                                                          and base.poitem        = POitem.PurchaseOrderItem
                                                          and base.material      = POitem.Material
    left outer join I_MaterialDocumentItem_2 as MatDocRev on  base.purchaseorder                 =  MatDocRev.PurchaseOrder
                                                          and base.poitem                        =  MatDocRev.PurchaseOrderItem
                                                          and base.material                      =  MatDocRev.Material
                                                          and MatDocRev.ReversedMaterialDocument <> ''
{
  key head.gateentrynumber                                                     as Gateentrynumber,
  key base.purchaseorder                                                       as PONumber,
  key base.poitem                                                              as Item,
  key base.scheduleline                                                        as ScheduleLine,
      base.purchaseordertype                                                   as POType,
      base.material                                                            as Material,
      base.materialdescription                                                 as Description,
      base.podate                                                              as Podate,
      base.quantityunit                                                        as Quantityunit,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      base.poquantity                                                          as QuantityUnit1,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      base.scheduledquantity                                                   as Scheduledquantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      base.invoicequantity                                                     as InvoiceQuantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      base.balancequantity                                                     as BalQuantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      base.receivedquantity                                                    as ReceivedQuantity,
      head.purchaseorder                                                       as PurchaseOrder,
      head.plant                                                               as Plant,
      head.supplierinvoicenumber                                               as SupplierInvoiceNumber,
      head.deliverynote                                                        as DeliveryNote,
      head.suppliername                                                        as SupplierName,
      base.unitprice                                                           as Unitprice,
      base.total                                                               as Total,
      base.componentissuenumber                                                as Componentissuenumber,
      base.createdby                                                           as Createdby,
      base.createdat                                                           as Createdat,
      base.lastchangedby                                                       as Lastchangedby,
      base.lastchangedat                                                       as Lastchangedat,
      base.locallastchangedat                                                  as Locallastchangedat,
      POitem.OverdelivTolrtdLmtRatioInPct,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      sum(MatDocRev.QuantityInEntryUnit )                                      as ReversedQuantity,
      @Semantics.quantity.unitOfMeasure: 'Quantityunit'
      (base.balancequantity + coalesce(sum(MatDocRev.QuantityInEntryUnit), 0)) as BalanceQuantity
}
group by
  head.gateentrynumber,
  base.poitem,
  base.scheduleline,
  base.purchaseorder,
  base.purchaseordertype,
  base.material,
  base.materialdescription,
  base.podate,
  base.quantityunit,
  base.poquantity,
  base.scheduledquantity,
  base.invoicequantity,
  base.balancequantity,
  base.receivedquantity,
  head.purchaseorder,
  head.plant,
  head.supplierinvoicenumber,
  head.deliverynote,
  head.suppliername,
  base.unitprice,
  base.total,
  base.componentissuenumber,
  base.createdby,
  base.createdat,
  base.lastchangedby,
  base.lastchangedat,
  base.locallastchangedat,
  POitem.OverdelivTolrtdLmtRatioInPct
