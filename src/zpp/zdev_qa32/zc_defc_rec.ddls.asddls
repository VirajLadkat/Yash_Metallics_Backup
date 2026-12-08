@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDEFC_REC'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DEFC_REC
  provider contract transactional_query
  as projection on ZR_DEFC_REC
  association [1..1] to ZR_DEFC_REC as _BaseEntity on $projection.Material = _BaseEntity.Material and $projection.Plant = _BaseEntity.Plant and $projection.Inspectionlot = _BaseEntity.Inspectionlot
{
  key Material,
  key Plant,
  key Inspectionlot,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  Srno,
  Materialname,
  Lotqty,
  Defectcodegroup,
  Defectcode,
  Defectrecorddate,
  Defectivequantity,
  Chargehandname,
  Defectcodename,
  Corerejectiontype,
  Corerejectiontypeqty,
  Castingdefectdate,
  Supplierdefect,
  Suppliernamedefect,
  Defectremark,
  _BaseEntity
}
