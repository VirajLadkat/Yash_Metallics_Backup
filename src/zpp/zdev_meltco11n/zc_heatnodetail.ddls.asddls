@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Heat no details projection'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZC_HEATNODETAIL as projection on ZI_HEATNODETAIL
{
    key Headerid,
    Productionorderno1,
    Date1,
    Plant1,
    Material1,
    Materialdesc1,
    Heatqty1,
    Units1,
    Noofheat1,
    Heatno1,
    User1,
    Time1,
    Serialno1,
    Heatunitconsumption1,
    Shift1,
    /* Associations */
    _Heatnocomponent: redirected to composition child ZC_HEATNOCOMP
}
