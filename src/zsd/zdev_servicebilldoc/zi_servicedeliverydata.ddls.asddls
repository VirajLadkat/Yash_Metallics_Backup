@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Service Delivery Data'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZI_ServiceDeliveryData
  as select from    I_DeliveryDocument             as header
    inner join      I_OutboundDeliveryItem         as item      on item.OutboundDelivery = header.DeliveryDocument

    left outer join I_Customer                     as c         on c.Customer = header.SoldToParty

    left outer join zdt_servbilldata               as billcbo   on billcbo.deliveryno = header.DeliveryDocument

    left outer join I_BillingDocumentItem          as billlitem on billlitem.BillingDocument = billcbo.billingdocument

    left outer join I_BillingDocumentItemPrcgElmnt as billprcg  on  billprcg.BillingDocument     = billlitem.BillingDocument
                                                                and billprcg.BillingDocumentItem = billlitem.BillingDocumentItem
                                                                and billprcg.ConditionType       = 'PPR0'
{
  key item.OutboundDelivery         as OutboundDelivery,
  key item.OutboundDeliveryItem     as OutboundDeliveryItem,
  key billcbo.billingdocument       as BillingDocument,
  key billlitem.BillingDocumentItem as BillingDocumentItem,

      item.Plant,
      item.Product                  as nonValuatedMaterial,
      item.BaseUnit                 as BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      item.ActualDeliveryQuantity   as DeliveryQuantity,
      header.SoldToParty            as Customer,
      c.CustomerName,
      header.YY1_JobWorkType_DLH    as JobworkType,
      header.YY1_Remark_DLH         as Remark,
      billcbo.material              as ValuatedMaterial,
      billcbo.serviceorder,
      billcbo.billingqty,

      billprcg.ConditionType,
      billprcg.ConditionRateAmount  as Rate,
      billlitem.TransactionCurrency as TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billlitem.NetAmount,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      billlitem.TaxAmount,

      //      header.DeliveryDate as DeliveryDate,
      header.ActualGoodsMovementDate as DeliveryDate,

      case
        when header.YY1_JobWorkType_DLH = 'JW_MR'
          or header.YY1_JobWorkType_DLH = 'JW_CR'
          or header.YY1_JobWorkType_DLH = 'JW_As_Cast'
          then 'Billing Not Relevant'

        when billcbo.billingdocument is null
          then 'Billing Pending'

        when billcbo.billingdocument = ''
          then 'Billing Pending'

        else 'Billing Completed'
      end                           as DeliveryStatus,
      
      cast(
        case
          when header.YY1_JobWorkType_DLH = 'JW_MR'
            or header.YY1_JobWorkType_DLH = 'JW_CR'
            or header.YY1_JobWorkType_DLH = 'JW_As_Cast'
            then 5                                   // blue   - Not Relevant
          when billcbo.billingdocument is null
            or billcbo.billingdocument = ''
            then 1                                   // red - Pending
          else 3                                     // green  - Completed
        end as abap.int1 )          as DeliveryCriticality,

      cast(
        case header.YY1_JobWorkType_DLH
          when 'JW_MR'      then 'MR Return'
          when 'JW_CR'      then 'CR Return'
          when 'JW_As_Cast' then 'As Cast'
          else 'Sales'
        end as abap.char(20) )      as DeliveryType
     
        
}
where
  header.DeliveryDocumentType = 'LO'
