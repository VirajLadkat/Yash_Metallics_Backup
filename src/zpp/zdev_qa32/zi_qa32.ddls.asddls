@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32
  as select from    I_InspectionLot               as insplot

    left outer join I_InspectionCharacteristic    as inspchar    on inspchar.InspectionLot     = insplot.InspectionLot
                                                                 and(
                                                                   inspchar.SelectedCodeSet    is not initial
                                                                   or inspchar.SelectedCodeSet = 'OD01'
                                                                   or inspchar.SelectedCodeSet = 'ID04'
                                                                   or inspchar.SelectedCodeSet = ''
                                                                 )

    left outer join I_ProductPlantBasic           as prod        on  prod.Product = insplot.Material
                                                                 and prod.Plant   = insplot.Plant

//    left outer join I_ProductStorageLocationBasic as prodstorage on  prodstorage.Product = insplot.Material
//                                                                 and prodstorage.Plant   = insplot.Plant

    left outer join I_PurchaseOrderItemAPI01      as po          on  po.PurchaseOrder     = insplot.PurchasingDocument
                                                                 and po.PurchaseOrderItem = insplot.PurchasingDocumentItem

    left outer join I_MaterialDocumentItem_2      as matdoc      on  matdoc.MaterialDocumentItem = insplot.MaterialDocumentItem
                                                                 and matdoc.MaterialDocument     = insplot.MaterialDocument
                                                                 and matdoc.MaterialDocumentYear = insplot.MaterialDocumentYear

  //    left outer join I_InspectionSelectedSet    as inspsel  on  inspsel.SelectedCodeSet      = inspchar.SelectedCodeSet
  //                                                           and inspsel.SelectedCodeSetPlant = inspchar.SelectedCodeSetPlant
  //                                                           and inspsel.InspectionCatalog    = '3'
  //
  //    left outer join I_UsageDecisionCode        as usagedc  on usagedc.UsageDecisionCodeGroup = inspchar.SelectedCodeSet


{
  key insplot.InspectionLot,
  key inspchar.InspectionCharacteristic,
  key insplot.Plant,
      insplot.Material,
      insplot.Batch,
      //      insplot.Plant,
      insplot.ManufacturingOrder,
      insplot.InspectionLotType,
      insplot.InspectionLotQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
      insplot.InspectionLotQuantity,
      insplot.InspLotIsStockPostingCompleted,
      insplot.InspectionLotHasUsageDecision,
      insplot.InspectionLotCreatedOn,
      insplot.Supplier,
      insplot.PurchasingDocument,
      insplot.PurchasingDocumentItem,
      insplot.MaterialDocument,
      insplot.MaterialDocumentItem,
      insplot.GoodsMovementType,
      insplot.InspectionLotStorageLocation,
      @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
      insplot.InspLotQtyToScrap,
      @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
      insplot.InspLotQtyToBlocked,
      @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
      insplot.InspLotQtyToFree,
      @Semantics.quantity.unitOfMeasure: 'InspectionLotQuantityUnit'
      insplot.InspLotQtyToReserves,
      insplot._InspLotUsageDecision.InspectionLotUsageDecisionCode,
      insplot._Supplier._EmailAddress.EmailAddress,
      insplot.InspLotCreatedOnLocalDate,
      insplot._Supplier.SupplierName,
      insplot._Supplier.SupplierFullName,
      insplot.InspectionLotOrigin,

      prod._Text.ProductDescription,
      prod._Product.YY1_AdditionalDescript_PRD,

      po._PurchaseOrder.PurchaseOrderType,
      po.PurchaseOrderItemText,
      
//      prodstorage.StorageLocation,
//      prodstorage._StorageLocation.StorageLocationName,      

      get_numeric_value( insplot.InspLotQtyToFree )
      + get_numeric_value( insplot.InspLotQtyToBlocked )
      + get_numeric_value( insplot.InspLotQtyToReserves)   as BlockedStock,

      matdoc._MaterialDocumentHeader.MaterialDocumentHeaderText,

      inspchar.InspPlanOperationInternalID,
      //      inspchar.InspectionCharacteristic,
      inspchar.InspectionSpecificationPlant,
      inspchar.SelectedCodeSet,
      inspchar.SelectedCodeSetPlant,
      inspchar._CharcAttribSelectedCodeSet.SelectedCodeSet as selectedset,
      inspchar._CharcAttribSelectedCodeSet.SelectedCodeSetText,
      inspchar.InspectionSpecificationText,
      inspchar.InspectionCharacteristicText,
      inspchar.InspSpecIsQuantitative,
      inspchar.InspectionSpecification,
      inspchar.InspSpecIsSelectedSetRequired,
      inspchar.InspSpecHasSamplingProcedure,
      inspchar.InspSpecIsDefectRecordingRqd,
      inspchar.InspectionCharacteristicStatus,
      inspchar.InspCharacteristicSampleSize,
      inspchar.InspSpecUpperLimit,
      inspchar.InspSpecTargetValue,
      inspchar.InspSpecLowerLimit,
      inspchar.InspectionSpecificationUnit

      //      inspsel.InspectionCatalog,
      //
      //      usagedc.UsageDecisionCodeText
}
