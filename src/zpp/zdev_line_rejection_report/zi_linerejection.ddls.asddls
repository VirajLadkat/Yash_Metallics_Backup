@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Line Rejection CDS Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LINEREJECTION
  as select from I_ManufacturingOrderOperation
{
  key  MfgOrderInternalID,
  key  OrderOperationInternalID,
   ObjectInternalID,
       ManufacturingOrder,
       ManufacturingOrderOperation_2,
       ManufacturingOrderType,
       MRPController,
       _MfgOrderOperationConf2.ConfirmationUnit,
       @Semantics.quantity.unitOfMeasure: 'ConfirmationUnit'
       _MfgOrderOperationConf2.ConfirmationScrapQuantity,
       ProductionUnit,
       _MfgOrderOperationConf2.YY1_RejectionType7_CFM,
       _MfgOrderOperationConf2.YY1_Shift_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType8_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType1_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType2_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason9_CFM,
       _MfgOrderOperationConf2.YY1_Scrap3_CFM,
       _MfgOrderOperationConf2.YY1_Scrap5_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType9_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason6_CFM,
       _MfgOrderOperationConf2.YY1_Scrap1_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason5_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType10_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason8_CFM,
       _MfgOrderOperationConf2.YY1_UserName_CFM,
       _MfgOrderOperationConf2.YY1_Scrap7_CFM,
       _MfgOrderOperationConf2.YY1_Scrap9_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason1_CFM,
       _MfgOrderOperationConf2.YY1_Scrap6_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason10_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason3_CFM,
       _MfgOrderOperationConf2.YY1_Scrap4_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason7_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason2_CFM,
       _MfgOrderOperationConf2.YY1_ScrapReason4_CFM,
       _MfgOrderOperationConf2.YY1_Scrap2_CFM,
       _MfgOrderOperationConf2.YY1_Scrap10_CFM,
       _MfgOrderOperationConf2.YY1_Scrap8_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType6_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType4_CFM,
       _MfgOrderOperationConf2.YY1_ChargeHandName_CFM,
       _MfgOrderOperationConf2.YY1_ChargeHandCode_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType5_CFM,
       _MfgOrderOperationConf2.YY1_RejectionType3_CFM,
       _Plant.Plant,
       _Plant.PlantName,
       _MRPController.MRPControllerName,
       _MfgOrderType._Text.ManufacturingOrderTypeName,
       _MfgOrderOperationConf2.PostingDate,
       _MfgOrderOperationConf2._WorkCenter.WorkCenter,
       _MfgOrderOperationConf2._WorkCenterText.WorkCenterText,
       _ManufacturingOrder.Product,
       _ManufacturingOrder._MaterialText.ProductName,
       _ManufacturingOrder._MaterialText._Product.YY1_AdditionalDescript_PRD,
       _ManufacturingOrder._Product._ESHProductPlant.YY1_BunchWeight_PLT,
       @Semantics.quantity.unitOfMeasure: 'ConfirmationUnit'
       cast(
         case
           when _ManufacturingOrder._Product._ESHProductPlant.YY1_BunchWeight_PLT is null
             or _ManufacturingOrder._Product._ESHProductPlant.YY1_BunchWeight_PLT = ''
           then cast( 0 as abap.dec( 13, 3 ) )
           else cast( _ManufacturingOrder._Product._ESHProductPlant.YY1_BunchWeight_PLT as abap.dec( 13, 3 ) )
         end
         * get_numeric_value( _MfgOrderOperationConf2.ConfirmationScrapQuantity )
         as abap.dec( 23, 3 ) ) as TotalWeight,
       _ManufacturingOrder._Product.YY1_MaterialGrade_PRD,
       _MfgOrderOperationConf2.MfgOrderConfirmationGroup,
       _MfgOrderOperationConf2.MfgOrderConfirmation,
       _MfgOrderOperationConf2.ConfirmationText,
       _MfgOrderOperationConf2.YY1_Defect1_CFM,
       _MfgOrderOperationConf2.YY1_Defect2_CFM,
       _MfgOrderOperationConf2.YY1_Defect3_CFM,
       _MfgOrderOperationConf2.YY1_Defect4_CFM,
       _MfgOrderOperationConf2.YY1_Defect5_CFM,
       _MfgOrderOperationConf2.YY1_Defect6_CFM,
       _MfgOrderOperationConf2.YY1_Defect7_CFM,
       _MfgOrderOperationConf2.YY1_Defect8_CFM,
       _MfgOrderOperationConf2.YY1_Defect9_CFM,
       _MfgOrderOperationConf2.YY1_Defect10_CFM
}
