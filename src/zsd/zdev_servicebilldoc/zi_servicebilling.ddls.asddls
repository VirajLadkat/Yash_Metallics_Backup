@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Service Billing'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_servicebilling as select from I_BillingDueListItem as a

left outer join I_SalesOrderItem as b on a.ReferenceSDDocument = b.SalesOrder
left outer join I_Customer as c on a.Customer = c.Customer

left outer join ZI_BilledQuantity as Billed
    on  Billed.SalesDocument       = b.SalesOrder
    and Billed.SalesDocumentItem   = b.SalesOrderItem
    and Billed.BillingQuantityUnit = b.OrderQuantityUnit
      
{
    key a.ReferenceSDDocument as ServiceOrder,
    c.Customer,
    c.CustomerName,
    b.Material,
    b.SalesOrderItem as SalesOrderItem,
     b.Plant,
    b.CreationDate as OrderDate,
    b.OrderQuantityUnit    as OrderQuantityUnit,
    @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
    b.OrderQuantity as OrderQuantity,
    b.BillingDocumentDate as BillingDate,
    @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
    Billed.BilledQuantity        as BillingQuantity
    
}
where a.ReferenceSDDocumentCategory = 'C'
and a.ReferenceSDDocumentType = 'TA'

group by
a.ReferenceSDDocument,
c.Customer,
c.CustomerName,
 b.Material,
 b.SalesOrderItem,
 b.Plant,
  b.CreationDate,
  b.OrderQuantityUnit,
  b.OrderQuantity,
  b.BillingDocumentDate,
Billed.BilledQuantity
