@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Heat No Deatils'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_HEATNODETAIL as select from zdt_heatnodetail
composition[0..*] of ZI_HEATNOCOMP as _Heatnocomponent
{
    key headerid as Headerid,
    productionorderno1 as Productionorderno1,
    date1 as Date1,
    plant1 as Plant1,
    material1 as Material1,
    materialdesc1 as Materialdesc1,
    heatqty1 as Heatqty1,
    units1 as Units1,
    noofheat1 as Noofheat1,
    heatno1 as Heatno1,
    user1 as User1,
    time1 as Time1,
    serialno1 as Serialno1,
    heatunitconsumption1 as Heatunitconsumption1,
    shift1 as Shift1,
    createdat               as CreatedAt,
    createdby               as CreatedBy,
    lastchangedby           as LastChangedBy,
    lastchangedat           as LastChangedAt,
    _Heatnocomponent
}
