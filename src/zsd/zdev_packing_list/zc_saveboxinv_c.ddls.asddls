@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTSAVEBOXINV_C'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_SAVEBOXINV_C
  as projection on ZR_SAVEBOXINV_C
  association [1..1] to ZR_SAVEBOXINV_C as _BaseEntity on  $projection.UUID    = _BaseEntity.UUID
                                                       and $projection.Cuuid   = _BaseEntity.Cuuid
                                                       and $projection.Invoice = _BaseEntity.Invoice
{
  key UUID,
  key Cuuid,
      Invoice,
      Dates,
      CustomerName,
      BoxName,
      BoxSerialno,
      BoxQuantity,
      ItemWeight,
      BoxWeight,
      PackingNo,
      NetWeight,
      GrossWeight,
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
      _Heads : redirected to parent ZC_SAVEBOXINV
}
