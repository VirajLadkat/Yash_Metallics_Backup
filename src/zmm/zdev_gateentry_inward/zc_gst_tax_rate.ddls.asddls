@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZGST_TAX_RATE'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GST_TAX_RATE
  provider contract transactional_query
  as projection on ZR_GST_TAX_RATE
  association [1..1] to ZR_GST_TAX_RATE as _BaseEntity on $projection.Taxcode = _BaseEntity.Taxcode
{
  key Taxcode,
      TaxCodeDescription,
      Igst,
      Sgst,
      Cgst,
      TDS,
      IsRCMApplicable,
      IsWITApplicable,
      @Semantics: {
        user.createdBy: true
      }
      Createdby,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Createdat,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Lastchangedby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Lastchangedat,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Locallastchangedat,
      _BaseEntity
}
