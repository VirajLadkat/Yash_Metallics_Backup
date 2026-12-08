@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Line Rejection Order Value Help CDS Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LINEREJ_ORDERVH
  as select from I_ManufacturingOrder
{
   key ManufacturingOrder,
       ManufacturingOrderText,
       ManufacturingOrderType
}
