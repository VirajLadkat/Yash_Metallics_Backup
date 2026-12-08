@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Heat no component projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZC_HEATNOCOMP as projection on ZI_HEATNOCOMP
{
    key Headerid,
    key Childid,
    Serialno1,
    Chargemixcomponent1,
    Cmixcompdesc1,
    Componentqty1,
    Componentunit1,
    /* Associations */
    _Head: redirected to parent ZC_HEATNODETAIL
}
