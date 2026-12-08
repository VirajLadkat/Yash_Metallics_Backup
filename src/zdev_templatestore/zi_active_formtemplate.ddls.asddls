@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Active Form Template Version'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ACTIVE_FORMTEMPLATE
  as select from ZI_FORM_TEMP as a
  association [0..1] to ZI_XDP_STORE as _xdp on _xdp.Templatename = a.Templatename
{
  key a.Templatename,
      _xdp.Version,
      _xdp.Formtemplate
}
where
  _xdp.Isactive = 'X'
