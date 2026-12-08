@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Storage Location Value Help Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_STORAGELOC_VH
  as select from I_StorageLocation
{
  key Plant,
  key StorageLocation,
      _Plant.PlantName,
      StorageLocationName
}
