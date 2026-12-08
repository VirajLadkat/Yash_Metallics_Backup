@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZMD61 Header Projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_PP_ZMD61
  as projection on ZI_PP_ZMD61
{
@EndUserText.label: 'Header UUID'
  key Headerid,
  @EndUserText.label:'Serial Number'
      Serialno1,
      @EndUserText.label:'Plant'
      Plant1,
      @EndUserText.label:'Material Code'
      Materialcode1,
      @EndUserText.label: 'Material Description'
      Materialdescription1,
      Createdat,
      Createdby,
      Lastchangedby,
      Lastchangedat,
      /* Associations */
      _Daily: redirected to composition child ZC_DAILYPLAN,
      _Monthly: redirected to composition child ZC_MONTHLYPLAN
}
