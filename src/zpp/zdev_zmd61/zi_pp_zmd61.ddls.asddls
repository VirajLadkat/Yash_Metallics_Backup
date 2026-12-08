@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZMD61 Header'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_PP_ZMD61
  as select from zdt_pp_zmd61
  composition [0..*] of ZI_DAILYPLAN   as _Daily
  composition [0..*] of ZI_MONTHLYPLAN as _Monthly
{
  key headerid             as Headerid,
      serialno1            as Serialno1,
      plant1               as Plant1,
      materialcode1        as Materialcode1,
      materialdescription1 as Materialdescription1,
      @Semantics.user.createdBy: true
      createdby            as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat            as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby        as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat        as Lastchangedat,
      _Daily,
      _Monthly
}
