@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'StockTransferReworkMat Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_StockTransferReworkMat
  as select from I_InspectionLot as a
{
  key  a.InspectionLot,
       a.MaterialDocument
}
