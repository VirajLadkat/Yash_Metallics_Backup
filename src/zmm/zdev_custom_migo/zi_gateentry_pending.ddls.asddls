@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Entry Pending data for MIGO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GATEENTRY_PENDING
  as select from    zdt_gateentry_in         as a
    left outer join zdt_gtentry_item         as _Item   on _Item.gateentrynumber = a.gateentrynumber
    left outer join I_PurchaseOrderItemAPI01 as _po     on  _po.PurchaseOrder     = _Item.purchaseorder
                                                        and _po.PurchaseOrderItem = _Item.poitem
    left outer join I_OutboundDeliveryItem   as _dlv    on  _dlv.OutboundDelivery = a.dcnumber
                                                        and _dlv.Material         = _Item.material
    left outer join I_Plant                  as _plant  on _plant.Plant = a.plant
    left outer join I_MaterialDocumentItem_2 as _matdoc on  _matdoc.PurchaseOrder           = _Item.purchaseorder
                                                        and _matdoc.PurchaseOrderItem       = _Item.poitem
                                                        and _matdoc.YY1_GateEntryNumber_MMI = a.gateentrynumber
    left outer join ZI_FREIGHT_SUPPLIER      as _frt    on  _frt.PurchaseOrder     = _Item.purchaseorder
                                                        and _frt.PurchaseOrderItem = _Item.poitem
{
  key a.gateentrynumber                  as GateEntryNumber,
  key _Item.poitem                       as Item,
  key _Item.scheduleline                 as ScheduleLine,
      a.purchaseorder                    as PurchaseOrder,
      a.plant                            as Plant,
      _plant.PlantName,
      a.dcnumber                         as DCNumber,
      a.suppliername                     as SupplierName,
      a.transportername                  as TransporterName,
      a.supplierinvoicedate              as SupplierInvoiceDate,
      a.supplierinvoicenumber            as SupplierInvoiceNumber,
      a.transporterinvoicenumber         as TransporterInvoiceNumber,
      a.ewaybillnumber                   as EWayBillNumber,
      a.ewaybilldate                     as EWayBillDate,
      a.einvoicenumber                   as EInvoiceNumber,
      a.einvoicedate                     as EInvoiceDate,
      a.vehiclenumber                    as VehicleNumber,
      a.modeoftransport                  as ModeOfTransport,
      _Item.purchaseorder                as PONumber,
      _Item.material                     as Material,
      _Item.purchaseordertype            as POType,
      _Item.materialdescription          as Description,
      _Item.podate                       as PODate,
      _Item.componentissuenumber         as ComponentIssueNumber,
      a.gatenumber                       as GateNumber,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      _Item.poquantity                   as POQuantity,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      _Item.scheduledquantity            as ScheduledQuantity,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      _Item.invoicequantity              as InvoiceQuantity,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      _Item.balancequantity              as BalanceQuantity,
      _Item.quantityunit                 as QuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      _Item.receivedquantity             as ReceivedQuantity,
      _Item.unitprice                    as UnitPrice,
      _Item.total,
      _po.MaterialGroup,
      _po.PurchasingDocumentDeletionCode as PurchasingDocumentDeletionC_1,
      _po.StorageLocation,
      _po.PurchaseOrderItemCategory,
      _po.ProfitCenter,
      _po.AccountAssignmentCategory,
      _po.StockType,
      _po.BR_NCM,
      _po._PurchaseOrder.PurchaseOrderType,
      _po._PurchaseOrder.PurchasingDocumentDeletionCode,
      _po._PurchaseOrder.ReleaseIsNotCompleted,
      _po._PurchaseOrder.Supplier,
      _po._PurOrdAcctAssignment.CostCenter,
      _po._PurOrdAcctAssignment.MasterFixedAsset,
      _po._PurOrdAcctAssignment.ProjectNetwork,
      _po._PurOrdAcctAssignment.GLAccount,
      _po._PurOrdAcctAssignment.FixedAsset,
      _po._PurOrdAcctAssignment.ControllingArea,
      _po._PurOrdAcctAssignment.WBSElementInternalID_2,
      _po._PurOrdAcctAssignment._CostCenterText[Language = $session.system_language].CostCenterDescription,
      _po.TaxCode,
      _po.BaseUnit,
      _po.OrderPriceUnit,
      _po.DocumentCurrency,
      _po.PurchaseOrderQuantityUnit,
      _po.Plant                          as Plant_1,
      _po.YY1_YY1_ItemText_PDI           as YY1_ItemText_PDI,
      _dlv.OutboundDeliveryItem,
      //      case _po.TaxCode
      //      when 'N0' then '00'
      //      when 'A0' then '05'
      //      when 'J1' then '18'
      //      when 'A1' then '05'
      //      when 'A2' then '40'
      //      when 'A3' then '40'
      //      when 'G1' then '00'
      //      when 'G2' then '00'
      //      when 'G3' then '18'
      //      when 'G4' then '18'
      //      when 'G5' then '18'
      //      else '00'
      //      end                                as Tax_Rate,
      _frt.ConditionRateValue,
      _matdoc.MaterialDocument,
      _matdoc.MaterialDocumentItem,
      _matdoc.PurchaseOrder              as MatDocPO,
      _matdoc.PurchaseOrderItem          as MatDocPOItem,
      case when _matdoc.PurchaseOrder is null
      then 'X'
      else ''
      end                                as PostingStatus

}
