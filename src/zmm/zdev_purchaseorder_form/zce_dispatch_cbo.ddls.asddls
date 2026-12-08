@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_DISPATCH_CBO'
@Search.searchable: true
@Metadata.allowExtensions: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity ZCE_DISPATCH_CBO
{
      @Search.defaultSearchElement: true
      @UI.lineItem  : [ { position: 10, label: 'Serial No' } ]
  key Sr_No    : abap.int4;

      @Search.defaultSearchElement: true
      @UI.lineItem  : [ { position: 20, label: 'Mode Of Dispatch' } ]
  key Dispatch : abap.char(50);

      //      @UI.lineItem  : [ { position: 30, label: 'Created Date' } ]
      //      createdat     : abp_creation_tstmpl;
      //
      //      @UI.lineItem  : [ { position: 40, label: 'createdby' } ]
      //      createdby     : abp_creation_user;
      //
      //      @UI.lineItem  : [ { position: 50, label: 'lastchangedby' } ]
      //
      //      lastchangedby : abp_locinst_lastchange_user;
      //
      //      @UI.lineItem  : [ { position: 60, label: 'lastchangedat' } ]
      //      lastchangedat : abp_locinst_lastchange_tstmpl;
}
