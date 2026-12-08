@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Invoice Details For Gate Out'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_INVOICE_DETAILS
  as select from I_BillingDocumentItem as Item
  association [0..1] to zdt_gateout_item       as _GOItem on  _GOItem.challan_no = Item.BillingDocument
                                                          and _GOItem.item_no    = Item.BillingDocumentItem
  association [0..1] to I_ProductDescription_2 as _desc   on  _desc.Product  = Item.Product
                                                          and _desc.Language = $session.system_language
{
  key BillingDocument,
  key BillingDocumentItem,
      BillingDocumentDate,
      BillToParty,
      _BillToParty.CustomerName,
      Material,
      _desc.ProductDescription,
      Plant,
      CompanyCode,
      _BillingDocument.YY1_VechicleNo_BDH,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      BillingQuantity,
      BillingQuantityUnit,
      _GOItem.gate_out_no
}
where
      _GOItem.challan_no       is null
  and Item.BillingDocumentType != 'S1'
  and Item.BillingDocumentType != 'S2'
