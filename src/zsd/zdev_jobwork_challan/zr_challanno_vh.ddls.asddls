@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'view entity for Distinct Challan No'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_CHALLANNO_VH
  as select distinct from ZI_JOB_WORK_CHALLAN

{
  key challan
}
