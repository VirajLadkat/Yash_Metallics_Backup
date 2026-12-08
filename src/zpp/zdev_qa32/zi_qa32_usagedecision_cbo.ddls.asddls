@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Usage Decision Database Table'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_QA32_UsageDecision_CBO as select from zdt_usage_dec
{
    key uiid as Uiid,
    key srno as Srno,
    key inspectionlot as Inspectionlot,
    key material as Material,
    key plant as Plant,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat,
    locallastchangedat as Locallastchangedat,
    materialname as Materialname,
    lotqty as Lotqty,
    unreststockstoragelocation as Unreststockstoragelocation,
    udcode as Udcode,
    udcodevaluation as Udcodevaluation,
    machiningrejection as Machiningrejection,
    castingrejection as Castingrejection,
    customerrejection as Customerrejection,
    foundryrejection as Foundryrejection,
    productiondate as Productiondate,
    remark as Remark,
    reworkreturnstorelocation as Reworkreturnstorelocation,
    scrapstock as Scrapstock,
    corerejection as Corerejection,
    reworkreturn as Reworkreturn,
    scrapstoragelocation as Scrapstoragelocation,
    udcodegroup as Udcodegroup,
    tourestricteduse as Tourestricteduse,
    udpostedby as Udpostedby,
    approvestatus as ApproveStatus
}
