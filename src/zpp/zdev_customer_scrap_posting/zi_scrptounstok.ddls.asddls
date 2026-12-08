@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Scrap transfer to Unrestricted Stock'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SCRPTOUNSTOK as select from zdt_scrptounstok
{
    key uiid as Uiid,
    key inspectionlot as Inspectionlot,
    materialdocument as Materialdocument,
    materialdocumentcheck as Materialdocumentcheck,
    scrapquantity as Scrapquantity,
    machiningrejection as Machiningrejection,
    castingrejection as Castingrejection,
    foundryrejection as Foundryrejection,
    corerejection as Corerejection,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat
}
