@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDEFC_REC'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DEFC_REC
  as select from ZDT_DEFC_REC
{
  key material as Material,
  key plant as Plant,
  key inspectionlot as Inspectionlot,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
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
