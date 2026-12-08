@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_SCRPTOUNSTOK Header Projection'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_SCRPTOUNSTOK 
provider contract transactional_query
as projection on ZI_SCRPTOUNSTOK
{
    key Uiid,
    key Inspectionlot,
    Materialdocument,
    Materialdocumentcheck,
    Scrapquantity,
    Machiningrejection,
    Castingrejection,
    Foundryrejection,
    Corerejection,
    Createdat,
    Createdby,
    Lastchangedby,
    Lastchangedat
}
