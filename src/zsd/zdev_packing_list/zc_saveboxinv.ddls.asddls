@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTSAVEBOXINV'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SAVEBOXINV
  provider contract transactional_query
  as projection on ZR_DTSAVEBOXINV
  association [1..1] to ZR_DTSAVEBOXINV as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Invoice = _BaseEntity.Invoice
{
  key UUID,
  key Invoice,
  ItemNO,
  MaterialName,
  UOM,
  Remark,
  NetWeight,
  GrossWeight,
  TotalWeight,
  No_of_boxes,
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
  _BaseEntity,
  _childs : redirected to composition child ZC_SAVEBOXINV_C
}
