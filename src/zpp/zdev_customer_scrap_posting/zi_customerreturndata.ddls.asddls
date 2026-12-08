@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CustomerReturnData Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CustomerReturnData
  as select from I_SalesDocumentItem as a
{

  key a.SalesDocument,
  key a.SalesDocumentItem,
      a.SalesDocumentItemText,
      a.Product,
      a.Division,
      a.CreationTime,
      a.CreationDate,
      a.CreatedByUser,
      a.PurchaseOrderByCustomer,
      a.OrderQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'OrderQuantityUnit'
      a.OrderQuantity,
      a.CustomerGroup,
      a.TransactionCurrency,
      @Semantics.amount.currencyCode: 'TransactionCurrency'
      a.NetAmount,
      a.Plant,
      a.StorageLocation,
      a.SalesOrganization,
      a.DistributionChannel,
      a.SalesDocumentType,
      a.SoldToParty,
      a._SoldToParty.OrganizationBPName2,
      a._SoldToParty.OrganizationBPName1,
      a._SalesDocument,
      a._Product,
      a._ProductText,
      a._Division,
      a._OrderQuantityUnit,
      a._CustomerGroup,
      a._Plant,
      a._StorageLocation,
      a._SalesOrganization,
      a._DistributionChannel,
      a._SalesDocumentType,
      a._SoldToParty,
      a._TransactionCurrency
}
where
  a.SalesDocumentType = 'CBAR'
