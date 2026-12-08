@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Line Rejection Plant Value Help CDS Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LINEREJ_PLANTVH
  as select from I_Plant
{
   key Plant,
       PlantName
}
