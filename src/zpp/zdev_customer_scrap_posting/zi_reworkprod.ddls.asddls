@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Rework Production'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_REWORKPROD as select from zdt_reworkprod
{
    key uiid as Uiid,
    plant as Plant,
    productionorder as Productionorder,
    inspectionlot as Inspectionlot,
    product as Product,
    productdesc as Productdesc,
    reworkqty as Reworkqty,
    uom as Uom,
    storageloc as Storageloc,
    reworkdate as Reworkdate,
    materialdocument as Materialdocument,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat
}
