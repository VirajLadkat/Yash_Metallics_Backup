@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZPURCH_OP_H'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_PURCH_OP_H
  provider contract transactional_query
  as projection on ZR_PURCH_OP_H
  association [1..1] to ZR_PURCH_OP_H as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Pono = _BaseEntity.Pono
{
  key UUID,
  key Pono,
  Supplier,
  PoDate,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.lastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  Lastchangedat,
  _BaseEntity,
  _POOperations: redirected to composition child ZC_PURCH_OP_I
}
