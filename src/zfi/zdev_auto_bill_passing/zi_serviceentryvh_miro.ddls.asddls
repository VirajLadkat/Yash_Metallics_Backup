@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Service Entry Value Help for MIRO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SERVICEENTRYVH_MIRO
  as select from ZI_GRNDATA_FORMIRO
{
  key ServiceEntrySheet,
  key ServiceEntrySheetName
}
where
  ServiceEntrySheet is not null
