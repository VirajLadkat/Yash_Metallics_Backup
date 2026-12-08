@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Form Template Header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_FORM_TEMP
  as select from zdt_form_temp
  composition [0..*] of ZI_XDP_STORE as _XDP
  composition [0..*] of ZI_XSD_STORE as _XSD
{
  key templatename       as Templatename,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat      as Lastchangedat,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchangedat as Locallastchangedat,

      _XDP,
      _XSD
}
