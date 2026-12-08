@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Supplier Rejection Database Table - CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32_SR as select from zdt_qa32_sr
{
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat,
    inspectionlot as Inspectionlot,
    supplierno as Supplierno,
    materialno as Materialno,
    rejectionqty as Rejectionqty,
    date1 as Date1,
    plant1 as Plant1,
    supplierdefect as Supplierdefect,
    defectremark as Defectremark
}
