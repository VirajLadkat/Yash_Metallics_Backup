@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZGSPPRTNR_CRD'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_GSPPRTNR_CRD
  provider contract transactional_query
  as projection on ZR_GSPPRTNR_CRD
  association [1..1] to ZR_GSPPRTNR_CRD as _BaseEntity on $projection.Gstin = _BaseEntity.Gstin
{
      @Consumption.valueHelpDefinition: [{entity:{ element: 'Gstin', name: 'ZC_PLANTGSTDATA' }}]
      @EndUserText.label: 'GSTIN No'
  key Gstin,
      ClientID,
      ClientSecret,
      Username,
      Password,
      EinvUserid,
      EinvPassword,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Createdat,
      @Semantics: {
        user.createdBy: true
      }
      Createdby,
      @Semantics: {
        systemDateTime.lastChangedAt: true
      }
      Lastchangedat,
      @Semantics: {
        user.lastChangedBy: true
      }
      Lastchangedby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Locallastchangedat,
      _BaseEntity
}
