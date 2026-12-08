@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CDS for getting inspection lot'
define root view entity ZI_InspectionLot
  as select from I_InspectionLot
{
  key InspectionLot,
      MaterialDocument,
      MaterialDocumentYear,
      Plant,
      Material
}
