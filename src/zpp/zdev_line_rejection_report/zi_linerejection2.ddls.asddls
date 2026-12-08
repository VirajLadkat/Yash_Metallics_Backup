@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Line Rejection CDS Data Definition2'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LINEREJECTION2
  as select from I_MfgOrderConfirmation        as mc
    inner join   I_ManufacturingOrder          as m      on m.ManufacturingOrder = mc.ManufacturingOrder
    inner join   I_ProductPlantBasic           as prdplt on  prdplt.Product = m.Product
                                                         and prdplt.Plant   = mc.Plant
    inner join   I_Product                     as prd    on prd.Product = prdplt.Product
    inner join   I_ProductDescription_2        as prddes on prddes.Product = prd.Product
    inner join   I_WorkCenter                  as wrkc   on wrkc.WorkCenterInternalID = mc.WorkCenterInternalID
    inner join   I_Plant                       as plant  on plant.Plant = mc.Plant
    inner join   I_ManufacturingOrderOperation as ordop  on  ordop.ManufacturingOrder            = mc.ManufacturingOrder
                                                         and ordop.ManufacturingOrderOperation_2 = mc.ManufacturingOrderOperation_2


{

  key mc.ManufacturingOrder,
      mc.ManufacturingOrderOperation_2,
      ordop.MfgOrderOperationText,
      mc.ManufacturingOrderType,
      m.MRPController,
      mc.ConfirmationUnit,
      @Semantics.quantity.unitOfMeasure: 'ConfirmationUnit'
      mc.ConfirmationScrapQuantity,
      mc.ProductionUnit,

      mc.YY1_Shift_CFM,
      mc.YY1_Scrap1_CFM,
      mc.YY1_ScrapReason1_CFM,
      mc.YY1_RejectionType1_CFM,
      mc.YY1_Scrap2_CFM,
      mc.YY1_ScrapReason2_CFM,
      mc.YY1_RejectionType2_CFM,
      mc.YY1_Scrap3_CFM,
      mc.YY1_ScrapReason3_CFM,
      mc.YY1_RejectionType3_CFM,
      mc.YY1_Scrap4_CFM,
      mc.YY1_ScrapReason4_CFM,
      mc.YY1_RejectionType4_CFM,
      mc.YY1_Scrap5_CFM,
      mc.YY1_ScrapReason5_CFM,
      mc.YY1_RejectionType5_CFM,
      mc.YY1_Scrap6_CFM,
      mc.YY1_ScrapReason6_CFM,
      mc.YY1_RejectionType6_CFM,
      mc.YY1_Scrap7_CFM,
      mc.YY1_ScrapReason7_CFM,
      mc.YY1_RejectionType7_CFM,
      mc.YY1_Scrap8_CFM,
      mc.YY1_ScrapReason8_CFM,
      mc.YY1_RejectionType8_CFM,
      mc.YY1_Scrap9_CFM,
      mc.YY1_ScrapReason9_CFM,
      mc.YY1_RejectionType9_CFM,
      mc.YY1_Scrap10_CFM,
      mc.YY1_ScrapReason10_CFM,
      mc.YY1_RejectionType10_CFM,
      mc.YY1_UserName_CFM,
      mc.YY1_ChargeHandName_CFM,
      mc.YY1_ChargeHandCode_CFM,
      mc.Plant,
      plant.PlantName,
      //mc.MRPControllerName,
      //mc.ManufacturingOrderTypeName,
      mc.PostingDate,
      wrkc.WorkCenter,
      wrkc._Text.WorkCenterText,
      m.Product,
      prddes.ProductDescription,
      prd.YY1_AdditionalDescript_PRD,
      prdplt.YY1_BunchWeight_PLT,
      cast(
               case
                 when prdplt.YY1_BunchWeight_PLT is null
                   or prdplt.YY1_BunchWeight_PLT = ''
                 then cast( 0 as abap.dec( 13, 3 ) )
                 else cast( prdplt.YY1_BunchWeight_PLT as abap.dec( 13, 3 ) )
               end
               * get_numeric_value( mc.ConfirmationScrapQuantity )
               as abap.dec( 23, 3 ) ) as TotalWeight,
      prd.YY1_MaterialGrade_PRD,
      mc.MfgOrderConfirmationGroup,
      mc.MfgOrderConfirmation,
      mc.ConfirmationText,
      mc.YY1_Defect1_CFM,
      mc.YY1_Defect2_CFM,
      mc.YY1_Defect3_CFM,
      mc.YY1_Defect4_CFM,
      mc.YY1_Defect5_CFM,
      mc.YY1_Defect6_CFM,
      mc.YY1_Defect7_CFM,
      mc.YY1_Defect8_CFM,
      mc.YY1_Defect9_CFM,
      mc.YY1_Defect10_CFM,
      mc.IsReversal,
      mc.IsReversed



}
where
      mc.ConfirmationScrapQuantity >  0
  and mc.IsReversal                != 'X'
  and mc.IsReversed                != 'X'
