@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Defect Code Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32DefectCode
  as select from I_DefectCodeText as defect
{
  defect.DefectCode,
  defect.DefectCodeGroup,
  defect.DefectCodeText,
  defect._DefectCodeGroup._Text.DefectCodeGroupText,
  defect.Language
}
