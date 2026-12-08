@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTORDERLOSS_NP'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_ORDERLOSS_NP
  provider contract transactional_query
  as projection on ZR_ORDERLOSS_NP
  association [1..1] to ZR_ORDERLOSS_NP as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Productionorderno1 = _BaseEntity.Productionorderno1 and $projection.Operationno = _BaseEntity.Operationno and $projection.Workcenter = _BaseEntity.Workcenter
{
  key UUID,
  key Productionorderno1,
  key Operationno,
  key Workcenter,
  Confirmationno,
  Confirmationgroup,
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
  _BaseEntity,
  /* Associations */
  _OrderLoss: redirected to composition child ZC_ORDERLOSS_NC
}
