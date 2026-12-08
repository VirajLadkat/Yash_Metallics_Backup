@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Defect Record Database Table'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32_DefectRecord_CBO as select from zdt_defc_rec
{
    key inspectionlot as Inspectionlot,
    key material as Material,
    key plant as Plant,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat,
    locallastchangedat as Locallastchangedat,
    srno as Srno,
    materialname as Materialname,
    lotqty as Lotqty,
    defectcodegroup as Defectcodegroup,
    defectcode as Defectcode,
    defectrecorddate as Defectrecorddate,
    defectivequantity as Defectivequantity,
    chargehandname as Chargehandname,
    defectcodename as Defectcodename,
    corerejectiontype as Corerejectiontype,
    corerejectiontypeqty as Corerejectiontypeqty,
    castingdefectdate as Castingdefectdate,
    supplierdefect as Supplierdefect,
    suppliernamedefect as Suppliernamedefect,
    defectremark as Defectremark
}
