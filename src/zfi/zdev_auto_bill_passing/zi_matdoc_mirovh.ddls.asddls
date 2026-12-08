@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Material Doc Value Help of Auto MIRO'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MATDOC_MIROVH
  as select distinct from ZI_GRNDATA_FORMIRO
{
  key MaterialDocument,
  key MaterialDocumentYear
}
where
  ServiceEntrySheet is null;
