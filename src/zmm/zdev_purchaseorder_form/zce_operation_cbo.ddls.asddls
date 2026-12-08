//@EndUserText.label: 'Custom Entity for ZDT_OPERATIONS'
//@ObjectModel.dataCategory: #VALUE_HELP
//@Search.searchable: true
//@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_OPERATIONS_PROVIDER'
//
//define custom entity ZCE_OPERATION_CBO
//{
//  key material                 : matnr;
//      subcontracting_operation : abap.char(500);
//      
//      @Semantics.currencyCode: true
//      currency                 : abap.cuky;
//      
//      @Semantics.amount.currencyCode: 'currency'
//      rate                     : abap.curr(5,2);
//}

//@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_OPERATIONS_PROVIDER'
//@Search.searchable: true
//define custom entity ZCE_OPERATION_CBO
//{
//  @Search.defaultSearchElement: true
//  @UI.lineItem: [ { position: 10, label: 'Material' } ]
//  key material : matnr;
//
//  @Search.defaultSearchElement: true
//  @UI.lineItem: [ { position: 20, label: 'Subcontracting Operation' } ]
//  subcontracting_operation : abap.char(500);
//
//  @UI.lineItem: [ { position: 30, label: 'Currency' } ]
//  currency : abap.cuky;
//
//  // Added the missing currency semantic bond to link to the currency element above
//  @Semantics.amount.currencyCode: 'currency'
//  @UI.lineItem: [ { position: 40, label: 'Rate' } ]
//  rate : abap.curr(5,2);
//}


@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_OPERATIONS_PROVIDER'
@Search.searchable: true
@Metadata.allowExtensions: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_OPERATION_CBO
{
  @Search.defaultSearchElement: true
  @UI.lineItem: [ { position: 10, label: 'Material' } ]
  key material : matnr;

  @Search.defaultSearchElement: true
  @UI.lineItem: [ { position: 20, label: 'Subcontracting Operation' } ]
  key subcontracting_operation : abap.char(500);

  @UI.lineItem: [ { position: 30, label: 'Currency' } ]
  key currency : abap.cuky;

  @Semantics.amount.currencyCode: 'currency'
  @UI.lineItem: [ { position: 40, label: 'Rate' } ]
  key rate : abap.curr(5,2);
}
