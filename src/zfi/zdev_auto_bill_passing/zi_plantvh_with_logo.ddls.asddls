@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Plant Value Help with Logo'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PLANTVH_WITH_LOGO
  as select from I_PlantStdVH
  association [0..1] to ZR_LOGO_INFO as _logo on _logo.Plant = I_PlantStdVH.Plant
{
  key Plant,
      PlantName ,
      _logo.LogoBase64
}
