@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer VH for Job Work Challan'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_CHALLAN_CUSTOMER_VH
  as select distinct from ZI_JOB_WORK_CHALLAN

{
  key Customer,
      OrganizationName1
}
