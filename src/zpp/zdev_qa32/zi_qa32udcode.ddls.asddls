@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 UD Code Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32UDCODE
  as select from    I_InspectionSelectedSet as inspsel

    left outer join I_UsageDecisionCode     as udcode on udcode.UsageDecisionCodeGroup = inspsel.SelectedCodeSet
  //                                                       and(
  //                                                             inspsel.InspectionCatalog      = '3'
  //                                                         and inspsel.SelectedCodeSet     = 'OD01'
  //                                                         and inspsel.SelectedCodeSet     = 'OD05'
  //                                                         and inspsel.SelectedCodeSet     = 'ID04'
  //                                                         and inspsel.SelectedCodeSet     = 'ST08'
  //                                                       )

{

  key inspsel.SelectedCodeSetPlant,
  key inspsel.InspectionCatalog,
  key inspsel.SelectedCodeSet,
      inspsel.SelectedCodeSetText,

      udcode.UsageDecisionCode,
      udcode.UsageDecisionCodeText

}

where
       inspsel.InspectionCatalog = '3'
  and(
       inspsel.SelectedCodeSet   = 'OD01'
    or inspsel.SelectedCodeSet   = 'ID04'
    or inspsel.SelectedCodeSet   = 'ST08'
    or inspsel.SelectedCodeSet   = 'OD05'
  )
