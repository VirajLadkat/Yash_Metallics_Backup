@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTINCOMINGGLS000'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTINCOMINGGLS000
  provider contract transactional_query
  as projection on ZR_DTINCOMINGGLS000
  association [1..1] to ZR_DTINCOMINGGLS000 as _BaseEntity on $projection.Companycode = _BaseEntity.Companycode and $projection.Incominggl = _BaseEntity.Incominggl
{
  key Companycode,
  key Incominggl,
  Housebank,
  Housebankaccount,
  MainGL,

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
