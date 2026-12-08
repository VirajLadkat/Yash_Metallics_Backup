@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'LR Report Status'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@Search.searchable: true
@UI.textArrangement: #TEXT_ONLY
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZC_DocumentTypeSelection
  as select from DDCDS_CUSTOMER_DOMAIN_VALUE_T( p_domain_name: 'ZDM_DOCUMENT_TYPE')
{
      @Search.defaultSearchElement: true
      @Search.fuzzinessThreshold: 0.8
      @Search.ranking: #HIGH
      @ObjectModel.text.element: ['text']
  key value_low,

      @Semantics.text: true
      text
}   
