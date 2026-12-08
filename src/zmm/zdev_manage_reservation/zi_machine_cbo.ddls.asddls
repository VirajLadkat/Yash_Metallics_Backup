@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Machine CBO Public Cloud Interface View'
@VDM.viewType: #BASIC

define view entity ZI_MACHINE_CBO
  as select from ZR_MACHINE_CBO
{
      @EndUserText.label: 'Company Code'
  key Companycode,

      @EndUserText.label: 'Plant'
  key Plant,

      @EndUserText.label: 'Machine ID'
  key Machine,

      @Semantics.systemDateTime.createdAt: true
      Createdat,

      Createdby,
      Lastchangedby,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      Lastchangedat
}
