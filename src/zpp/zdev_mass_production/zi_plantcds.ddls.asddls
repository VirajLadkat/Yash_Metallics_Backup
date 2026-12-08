@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_PLANTCDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PLANTCDS
  as select from I_Plant
{
  key Plant,
      PlantName
}
