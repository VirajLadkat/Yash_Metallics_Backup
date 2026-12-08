@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTTAXRATE_CBO'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZC_TAXRATE_CBO
  provider contract transactional_query
  as projection on ZR_TAXRATE_CBO
  association [1..1] to ZR_TAXRATE_CBO as _BaseEntity on $projection.Taxcode = _BaseEntity.Taxcode
{
  key Taxcode,
  Igstrate,
  Sgstrate,
  Cgstrate,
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
  _BaseEntity
}
