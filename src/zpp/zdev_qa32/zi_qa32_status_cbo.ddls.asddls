@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Status Record Database Table'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32_Status_CBO as select from zdt_qa32status
{
key inspectionlot as Inspectionlot,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat,
    defectrecord as Defectrecord,
    resultrecord as Resultrecord,
    usagedecision as Usagedecision
}
