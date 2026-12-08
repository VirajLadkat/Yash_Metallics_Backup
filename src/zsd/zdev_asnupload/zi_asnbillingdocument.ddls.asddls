@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ASN Billing Document Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ASNBillingDocument
  as select from    I_BillingDocumentItem as billdocitem

    left outer join I_BillingDocument     as billdoc on billdoc.BillingDocument = billdocitem.BillingDocument
    
    left outer join I_BillingDocumentItemPrcgElmnt as billdocprgelement on billdocprgelement.BillingDocument = billdocitem.BillingDocument
{
  key billdocitem.BillingDocument,
  key billdocitem.BillingDocumentItem,
      billdoc.PurchaseOrderByCustomer,
      billdoc.CreationDate,
      billdoc.YY1_VechicleNo_BDH,

      billdocitem.YY1_POSrNo_BDI,
      billdocitem.Product,
      billdocitem.BillingQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      billdocitem.BillingQuantity,
      billdocitem.Plant,
      billdocitem.CompanyCode
}
