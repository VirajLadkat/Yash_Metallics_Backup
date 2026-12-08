@EndUserText.label: 'Form Template Header - Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity ZC_FORM_TEMP
  provider contract transactional_query
  as projection on ZI_FORM_TEMP
{
@EndUserText.label: 'Template Name'
  key Templatename,

      Createdby,
      Createdat,
      Lastchangedby,
      Lastchangedat,
      Locallastchangedat,

            _XDP : redirected to composition child ZC_XDP_STORE,
            _XSD : redirected to composition child ZC_XSD_STORE
}
