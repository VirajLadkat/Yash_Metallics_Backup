@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Item Details'
define view entity ZI_OUTBDELIVERYITEM_DATA
  as select from ZI_OUTBDELIVERYITEM_BASE as item
{
  key item.OutboundDelivery,
  key item.OutboundDeliveryItem,
      item.DeliveryDocument,
      item.DeliveryDocumentItem,
      item.Product,
      item.YY1_Valuatedmaterial_PRD,
      item.ProductDescription,
      item.Plant,
      item.AddressID,
      item.ValuationArea,
      item.CompanyCode,
      item.DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      item.ActualDeliveryQuantity,
      item.ConsumptionTaxCtrlCode,
      item.Currency,
      item.InventoryValuationProcedure,
      @Semantics.amount.currencyCode: 'Currency'
      item.StandardPrice,
      @Semantics.amount.currencyCode: 'Currency'
      item.MovingAveragePrice,
      @Semantics.amount.currencyCode: 'YY1_RatePcs_DLIC'
      item.YY1_RatePcs_DLI,
      item.YY1_RatePcs_DLIC,
      item.YY1_Tax_DLI,

      item.Price,
      item.NetItemPrice,
      item.TaxRate,
      item.CGSTRate,
      item.SGSTRate,
      item.IGSTRate,

      // CGSTAmount = (CGSTRate * NetItemPrice) / 100
      cast(
        division(
          item.CGSTRate * item.NetItemPrice,
          100, 2
        ) as abap.dec(15, 2)
      )                                 as CGSTAmount,

      // SGSTAmount = (SGSTRate * NetItemPrice) / 100
      cast(
        division(
          item.SGSTRate * item.NetItemPrice,
          100, 2
        ) as abap.dec(15, 2)
      )                                 as SGSTAmount,

      cast( 0.00 as abap.dec( 15, 2 ) ) as IGSTAmount
}
