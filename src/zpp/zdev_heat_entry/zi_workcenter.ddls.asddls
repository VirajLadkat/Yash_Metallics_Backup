@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DD for Work Center'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_WorkCenter
  as select from I_WorkCenter as a
{
  key a.WorkCenterInternalID,
  key a.Plant,
  key a.WorkCenterTypeCode,

      a.WorkCenter,
      a._Text.WorkCenterText,
      a.WorkCenterCategoryCode
}
