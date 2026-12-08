@EndUserText.label: 'Custom Entity for ZDT_VEHICLENOCBO'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_CE_VEHICLENO_CBO'
@Search.searchable: true
@Metadata.allowExtensions: true
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.resultSet.sizeCategory: #XS
define custom entity zce_vehicle_No
{
 
  @Search.defaultSearchElement: true
      @UI.lineItem  : [ { position: 10, label: 'Serial No' } ]
  key Sr_No    : abap.int4;
    
      @Search.defaultSearchElement: true
      @UI.lineItem  : [ { position: 10, label: 'Vehicle_No' } ]
  key Vehicle_No : abap.char(10);
  
//    @Search.defaultSearchElement: true
//      @UI.lineItem  : [ { position: 10, label: 'Transporter' } ]
//  key  TransporterName : lifnr ;
}
