@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Charge Hand User Database Table'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_QA32_User_CBO as select from zdt_qa32_user
{
    key plant as Plant,
    key employeeid as Employeeid,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat,
    employeeanme as Employeeanme
}
