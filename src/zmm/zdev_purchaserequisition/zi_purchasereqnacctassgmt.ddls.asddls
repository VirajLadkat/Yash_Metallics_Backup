//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Purchase Requisition Account Assignment'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_PurchaseReqnAcctAssgmt
//  as select from I_PurReqnAcctAssgmtAPI01 as a
//{
//  key a.PurchaseRequisition,
//  key a.PurchaseRequisitionItem,
//  key a.PurchaseRequisitionAccountAssignment, 
//  a.CostCenter,
//  a.GLAccount,
//  a.BusinessArea,
//  a.SalesOrder,
//  a.SalesOrderItem
//}

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for Purchase Requisition List'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PurchaseReqnAcctAssgmt
  as select from I_PurchaseRequisitionItemAPI01 as a

    association [0..1] to I_Address_2 as _DeliveryAddress
      on $projection.ItemDeliveryAddressID = _DeliveryAddress.AddressID

//  association to parent ZI_PurchaseRequisitionList  as _PurchaseRequisition
//
//    on $projection.PurchaseRequisition =  _PurchaseRequisition.PurchaseRequisition
// association [0..*] to I_PurReqnAcctAssgmtAPI01 as _AccountAssignment
//    on $projection.PurchaseRequisition = _AccountAssignment.PurchaseRequisition
//   and $projection.PurchaseRequisitionItem = _AccountAssignment.PurchaseRequisitionItem
    
    
{
      key a.PurchaseRequisition,
      key a.PurchaseRequisitionItem,
      a.PurchasingDocument,
      a.PurchasingDocumentItem,
      a.PurReqnReleaseStatus,
      a.PurchasingDocumentSubtype,
      a.PurchasingDocumentItemCategory,
      a.PurchaseRequisitionItemText,
      a.AccountAssignmentCategory,
      a.Material,
      a.MaterialGroup,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.RequestedQuantity,
      a.BaseUnit,
//      a.BaseUnitISOCode,
      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
      a.PurchaseRequisitionPrice,
      a.PurReqnPriceQuantity,
      a.MaterialGoodsReceiptDuration,
      a.PurchasingOrganization,
      a.PurchasingGroup,
      a.Plant,
      a.CompanyCode,
      a.SourceOfSupplyIsAssigned,
      a.SupplyingPlant,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      a.OrderedQuantity,
      a.DeliveryDate,
      a.PurchaseRequisitionReleaseDate,
      a.ProcessingStatus,
//      a.ExternalApprovalStatus,
      a.PurchasingInfoRecord,
      a.Supplier,
      a.IsDeleted,
      a.FixedSupplier,
      a.RequisitionerName,
      a.CreatedByUser as CreatedBy,
      a.PurReqCreationDate,
      a.PurReqnItemCurrency,
      a.MaterialPlannedDeliveryDurn,
      a.DelivDateCategory,
      a.MultipleAcctAssgmtDistribution,
      a.StorageLocation,
      a.PurReqnSSPRequestor,
      a.PurReqnSSPAuthor,
      a.PurchaseContract,
      a.PurReqnSourceOfSupplyType,
      a.PurchaseContractItem,
      a.ConsumptionPosting,
      a.PurReqnOrigin,
      a.PurReqnSSPCatalog,
      a.PurReqnSSPCatalogItem,
      a.PurReqnSSPCrossCatalogItem,
//      a.PurReqnItemBlockingStatus,
      a.PurReqnItemBlockingReasonText,
      a.Language,
      a.IsClosed,
      a.ReleaseIsNotCompleted,
      a.ServicePerformer,
      a.ProductType as ProductTypeCode,
      a.PerformancePeriodStartDate,
      a.PerformancePeriodEndDate,
//      a.PurchaseOrderPriceType,
      a.SupplierMaterialNumber,
      a.Batch,
      a.MaterialRevisionLevel,
      a.MinRemainingShelfLife,
      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
      a.ItemNetAmount,
      a.TaxCode,
      a.GoodsReceiptIsExpected,
      a.InvoiceIsExpected,
      a.GoodsReceiptIsNonValuated,
      a.RequirementTracking,
      a.MRPController,
      a.PurchaseRequisitionIsFixed,
      a.LastChangeDateTime,
      a.Reservation,
      a.ItemDeliveryAddressID,
//      a.PurReqnReceivingCustomer,
//      a.Subcontractor,
      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
      a.ExpectedOverallLimitAmount,
      @Semantics.amount.currencyCode: 'PurReqnItemCurrency'
      a.OverallLimitAmount,
      a.PurContractForOverallLimit,
      a.PurContractItemForOverallLimit,
//      a.PurReqnExternalReference,
//      a.PurReqnItemExternalReference,
//      a.PurReqnExternalSystemId,
      a.ProcurementHubSourceSystem,
      a.ExtPlantForPurg,
      a.ExtCompanyCodeForPurg,
//      a.SSPAuthorExternalBPIdnNumber,
//      a.SSPReqrUserId,

      // Associations
      _PurchaseRequisition,
//      _PurchaseReqnAcctAssgmt

//      a.ItemDeliveryAddressID,
      case 
        when a.ManualDeliveryAddressID is not initial then a.ManualDeliveryAddressID
        else a.ItemDeliveryAddressID
      end as DeliveryAddressID,
      
      _DeliveryAddress.AddresseeFullName as DeliveryAddressName, 
      _DeliveryAddress.StreetName        as DeliveryStreet,
      _DeliveryAddress.PostalCode        as DeliveryPostalCode, 
      _DeliveryAddress.CityName          as DeliveryCity,      
      _DeliveryAddress.Country           as DeliveryCountry,
       a.PurReqCreationDate                  as RequestDate, 
      a.PurchaseRequisitionReleaseDate      as ReleaseDate
      
//      _AccountAssignment

}
