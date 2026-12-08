@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Tooling bom component  data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_TOOLBOMCOMP as select from zdt_toolbomcomp
association to parent ZI_TOOLINGBOM as _Head on _Head.headerid = $projection.headerid
{
    key headerid as Headerid,
    key childid as Childid,
    bomno as Bomno,
    product as Product,
    plant as Plant,
    baseqty as Baseqty,
    component as Component,
    componentdesc as Componentdesc,
    units as Units,
    noofinserts as Noofinserts,
    toollifecuttingedge as Toollifecuttingedge,
    noofcuttingedge as Noofcuttingedge,
    @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat      as Lastchangedat,
      _Head
}
