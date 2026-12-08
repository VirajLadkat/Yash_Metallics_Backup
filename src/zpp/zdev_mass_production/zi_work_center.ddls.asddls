@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_WORK_CENTER cds data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_WORK_CENTER
  as select from I_WorkCenter
{
  key WorkCenter,
  key WorkCenterInternalID,
      _Text.WorkCenterText,
      Plant

}
