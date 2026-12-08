@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for cost center'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CostCenter as select from I_CostCenter as a
{
  key a.CostCenter,
  a.ControllingArea,
  a.ValidityEndDate,
  a.CompanyCode,
  a.CostCtrResponsiblePersonName,
  a.CostCtrResponsibleUser,
  a._Text.CostCenterDescription
    
}
