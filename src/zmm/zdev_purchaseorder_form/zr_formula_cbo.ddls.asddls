@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTFORMULA_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_FORMULA_CBO
  as select from ZDT_FORMULA_CBO
{
  key material_name as MaterialName,
  key plant as Plant,
  formula as Formula,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
