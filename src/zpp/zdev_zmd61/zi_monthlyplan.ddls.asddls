@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Monthly Plan'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MONTHLYPLAN
  as select from zdt_monthplan
  association to parent ZI_PP_ZMD61 as _Head on _Head.Headerid = $projection.Headerid
{
  key headerid            as Headerid,
  key childid             as Childid,
      serialno1           as Serialno1,
      version1            as Version1,
      versionactive1      as Versionactive1,
      uom1                as Uom1,
      updatedversion1     as Updatedversion1,
      updatedversiondate1 as Updatedversiondate1,
      year1               as Year1,
      month1              as Month1,
      month2              as Month2,
      month3              as Month3,
      month4              as Month4,
      month5              as Month5,
      month6              as Month6,
      month7              as Month7,
      month8              as Month8,
      month9              as Month9,
      month10             as Month10,
      month11             as Month11,
      month12             as Month12,
      @Semantics.user.createdBy: true
      createdby           as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat           as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby       as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat       as Lastchangedat,
      _Head
}
