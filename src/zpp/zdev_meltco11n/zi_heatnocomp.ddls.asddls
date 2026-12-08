@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'DD for Heat no component'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_HEATNOCOMP as select from zdt_heatnocomp
association to parent ZI_HEATNODETAIL as _Head on _Head.Headerid = $projection.Headerid
{
    key headerid as Headerid,
    key childid as Childid,
    serialno1 as Serialno1,
    chargemixcomponent1 as Chargemixcomponent1,
    cmixcompdesc1 as Cmixcompdesc1,
    componentqty1 as Componentqty1,
    componentunit1 as Componentunit1,
    createdat               as CreatedAt,
    createdby               as CreatedBy,
    lastchangedby           as LastChangedBy,
    lastchangedat           as LastChangedAt,
    _Head
}
