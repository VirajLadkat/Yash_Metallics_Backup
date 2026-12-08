@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZLOGO_ADDRESS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_LOGO_ADDRESS
  as select from ZDT_LOGO_ADDRESS
{
  key plant as Plant,
  company_code as CompanyCode,
  company_name as CompanyName,
  company_address as CompanyAddress,
  company_gstin as CompanyGstin,
  company_pan as CompanyPan,
  company_email as CompanyEmail,
  form_code as FormCode,
  logo_base64 as LogoBase64,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat
}
