@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Planned Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PlannedDetails
  as select from I_PlndIndepRqmtByIntKey     as Head
    inner join   I_PlndIndepRqmtItemByIntKey as Item on(
      Item.PlndIndepRqmtInternalID = Head.PlndIndepRqmtInternalID
    )

{
  key Head.PlndIndepRqmtInternalID,
  key Head.Product,
  key Head.Plant,
  key Head.PlndIndepRqmtVersion,
  key Head.PlndIndepRqmtType,
  key Item.WorkingDayDate as PlndIndepRqmtPeriod,
  key Head.PlndIndepRqmtIsActive,
      Head.RequirementPlan,
      Head.RequirementSegment,
      Head._Product._Text[ Language = $session.system_language ].ProductName,
      case
        when Item.ForecastPeriodType = '1'
        then 'D'
        when Item.ForecastPeriodType = '3'
        then 'M'
        else ''
        end               as PeriodType,
      Item.BaseUnit,
      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      Item.PlannedQuantity
}
where
  Head.PlndIndepRqmtIsActive = 'X'
