@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ReworkOrderTransfer4AP data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ReworkOrderTransfer4AP
  as select from zdt_usage_dec as a
{
  key   a.uiid,
  key   a.inspectionlot,
  key   a.material,
  key   a.plant,
        a.materialname,
        a.reworkreturn,
        a.reworkreturnstorelocation
}
