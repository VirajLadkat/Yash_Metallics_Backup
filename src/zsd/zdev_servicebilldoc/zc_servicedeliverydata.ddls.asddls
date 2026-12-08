@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Service Delivery Billing Report'
@Metadata.allowExtensions: true
@Search.searchable: false

define view entity ZC_ServiceDeliveryData
  as select from ZI_ServiceDeliveryData
{
      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_SD_DeliveryVH', element: 'OutboundDelivery' }
      }]
      @Search.defaultSearchElement: true
  key OutboundDelivery,

  key OutboundDeliveryItem,
  key BillingDocument,
  key BillingDocumentItem,

      @Consumption.valueHelpDefinition: [{
        entity: { name: 'I_Plant', element: 'Plant' }
      }]
      Plant,

      @Consumption.filter: {
        selectionType: #INTERVAL,
        multipleSelections: false
      }
      DeliveryDate,

      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_SD_CustomerVH', element: 'Customer' }
      }]
      Customer,

      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_SD_MaterialVH', element: 'Material' }
      }]
      @Search.defaultSearchElement: true
      nonValuatedMaterial,

      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_SD_ValMaterialVH', element: 'ValuatedMaterial' }
      }]
      @Search.defaultSearchElement: true
      ValuatedMaterial,

      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_DeliveryStatusVH', element: 'StatusText' }
      }]
      @Search.defaultSearchElement: true
      DeliveryStatus,
      
      DeliveryCriticality,
      
      @Consumption.valueHelpDefinition: [{
        entity: { name: 'ZI_DeliveryTypeVH', element: 'StatusText' }
      }]
      @Search.defaultSearchElement: true
      DeliveryType,

      CustomerName,
      BaseUnit,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      DeliveryQuantity,

      serviceorder,
      JobworkType,
      Remark,
      billingqty,
      ConditionType,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      Rate,

      TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      NetAmount,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      TaxAmount
}
