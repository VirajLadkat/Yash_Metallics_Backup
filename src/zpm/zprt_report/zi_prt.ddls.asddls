@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PRT Tools Database Table'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PRT as select from zdt_prt
{
    key uuid as Uuid,
    key plant as Plant,
    key equipment as Equipment,
    description as Description,
    cavity as Cavity,
    createdon as Createdon,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedon as Lastchangedon
}
