@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Distribution channel F4 help Cds'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
@UI.textArrangement: #TEXT_ONLY
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZC_DistributionchnlSelection
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZDM_DISTRIBUTIONCHANNEL')
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
  key value_low,

      text
}
