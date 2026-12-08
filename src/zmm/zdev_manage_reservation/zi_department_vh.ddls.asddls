@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Department Value For Custom field'
@ObjectModel.dataCategory: #VALUE_HELP
@Search.searchable: true
define view entity ZI_DEPARTMENT_VH
  as select from zdt_depart_cbo
{
      @ObjectModel.text.element: [ 'Dept' ]
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
  key dept as Dept
}
