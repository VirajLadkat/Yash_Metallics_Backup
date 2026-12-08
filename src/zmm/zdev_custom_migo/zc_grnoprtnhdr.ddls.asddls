@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZGRNOPRTNHDR'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GRNOPRTNHDR
  provider contract transactional_query
  as projection on ZR_GRNOPRTNHDR
  association [1..1] to ZR_GRNOPRTNHDR as _BaseEntity on $projection.PLANT = _BaseEntity.PLANT and $projection.SUPPLIER = _BaseEntity.SUPPLIER and $projection.POSTINGDATE = _BaseEntity.POSTINGDATE and $projection.PURCHASEORDER = _BaseEntity.PURCHASEORDER
{
  key Plant,
  key Supplier,
  key Postingdate,
  key Purchaseorder,
  Suppliername,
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
  _Operations: redirected to composition child ZC_GRNOPRTITM
}
