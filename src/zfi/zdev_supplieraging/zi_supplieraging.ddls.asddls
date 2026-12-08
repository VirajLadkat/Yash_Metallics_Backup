//@EndUserText.label: 'Data definition for Supplier Aging'
//@UI: {
//  headerInfo: {
//    typeName: 'Supplier Aging Report',
//    typeNamePlural: 'Supplier Aging Report',
//    title: { value: 'Supplier' },
//    description: { value: 'supplier' }
//  }
//}
//@AccessControl.authorizationCheck: #CHECK
//@Metadata.ignorePropagatedAnnotations: true
//@Consumption.semanticObject: 'SupplierAging'
//define view entity  ZI_SupplierAging
//with parameters AsOnDate: datum 
//as select from ZI_AgingCalculation( AsOnDate: $parameters.AsOnDate )
//{
//    @UI.facet                   : [
//                           {
//                             id :  'Supplier_aging_report',
//                             purpose    :  #STANDARD,
//                             type       :  #IDENTIFICATION_REFERENCE,
//                             label      :  'Supplier Aging Report',
//                             position   : 10 }
//                         ]
//    @UI.lineItem                : [{ position:10, label: 'Supplier' }]
//    @UI.identification          : [{ position:10, label: 'Supplier' }]
//    @UI.selectionField          : [{ position:20 }]
//    @EndUserText.label          : 'Supplier'
//    key Supplier,
//    
//    @UI.lineItem                : [{ position:20, label: 'Supplier Name' }]
//    @UI.identification          : [{ position:20, label: 'Supplier Name' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Supplier Name'
//    key PartyName,
//    
//    @UI.selectionField: [{ position: 11 }]
//    @EndUserText.label: 'Company Code'
//    key CompanyCode,
//    
//    @UI.selectionField: [{ position: 15 }]
//    @EndUserText.label: 'Plant'
//    key Plant,
//        
//    @UI.lineItem                : [{ position:30, label:'No Due' }]
//    @UI.identification          : [{ position:30, label:'No Due' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'No Due Amt'
//    sum( Amt_NotDue   ) as Amt_NotDue,
//    
//    
//    @UI.lineItem                : [{ position:40, label:'Amt 0-30 Days' }]
//    @UI.identification          : [{ position:40, label:'Amt 0-30 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 0-30 Days'
//    sum( Amt_0_30     ) as Amt_0_30,
//    
//    @UI.lineItem                : [{ position:50, label:'Amt 31-60 Days' }]
//    @UI.identification          : [{ position:50, label:'Amt 31-60 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 31-60 Days'
//    sum( Amt_31_60    ) as Amt_31_60,
//    
//    @UI.lineItem                : [{ position:60, label:'Amt 61-90 Days' }]
//    @UI.identification          : [{ position:60, label:'Amt 61-90 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 61-90 Days'
//    sum( Amt_61_90    ) as Amt_61_90,
//    
//    @UI.lineItem                : [{ position:70, label:'Amt 91-120 Days' }]
//    @UI.identification          : [{ position:70, label:'Amt 91-120 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 91-120 Days'
//    sum( Amt_91_120   ) as Amt_91_120,
//    
//    @UI.lineItem                : [{ position:80, label:'Amt 121-150 Days' }]
//    @UI.identification          : [{ position:80, label:'Amt 121-150 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 121-150 Days'
//    sum( Amt_121_150  ) as Amt_121_150,
//    
//    @UI.lineItem                : [{ position:90, label:'Amt 151-180 Days' }]
//    @UI.identification          : [{ position:90, label:'Amt 151-180 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 151-180 Days'
//    sum( Amt_151_180  ) as Amt_151_180,
//    
//    @UI.lineItem                : [{ position:100, label:'Amt 181-210 Days' }]
//    @UI.identification          : [{ position:100, label:'Amt 181-210 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt 181-210 Days'
//    sum( Amt_181_210  ) as Amt_181_210,
//    
//    @UI.lineItem                : [{ position:110, label:'Amt Above 210 Days' }]
//    @UI.identification          : [{ position:110, label:'Amt Above 210 Days' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Amt Above 210 Days'
//    sum( Amt_210_Plus ) as Amt_210_Plus
//}
//group by CompanyCode,Plant,Supplier, PartyName
//    
//

//@EndUserText.label: 'Data definition for Supplier Aging'
//@UI: {
//  headerInfo: {
//    typeName: 'Supplier Aging Report',
//    typeNamePlural: 'Supplier Aging Report',
//    title: { value: 'Supplier' },
//    description: { value: 'PartyName' }
//  }
//}
//@AccessControl.authorizationCheck: #CHECK
//@Metadata.ignorePropagatedAnnotations: true
//@Consumption.semanticObject: 'SupplierAging'
//define view entity ZI_SupplierAging
//  with parameters AsOnDate : datum
//  as select from ZI_AgingCalculation( AsOnDate: $parameters.AsOnDate )
//
//  association [0..*] to ZI_SupplierAgingDetail as _Details
//    on  $projection.Supplier    = _Details.Supplier
//    and $projection.CompanyCode = _Details.CompanyCode
//{
//    @UI.facet                   : [
//                           {
//                             id :  'Supplier_aging_report',
//                             purpose    :  #STANDARD,
//                             type       :  #IDENTIFICATION_REFERENCE,
//                             label      :  'Supplier Aging Report',
//                             position   : 10 },
//                           {
//                             id :  'Document_details',
//                             purpose    :  #STANDARD,
//                             type       :  #LINEITEM_REFERENCE,
//                             label      :  'Line Items',
//                             position   : 20,
//                             targetElement : '_Details' }
//                         ]
//    @UI.lineItem                : [{ position:10, label: 'Supplier' }]
//    @UI.identification          : [{ position:10, label: 'Supplier' }]
//    @UI.selectionField          : [{ position:20 }]
//    @EndUserText.label          : 'Supplier'
//    key Supplier,
//
//    @UI.lineItem                : [{ position:15, label: 'Company Code' }]
//    @UI.identification          : [{ position:15, label: 'Company Code' }]
//    @UI.selectionField          : [{ position:11 }]
//    @EndUserText.label          : 'Company Code'
//    key CompanyCode,
//
//    @UI.lineItem                : [{ position:20, label: 'Supplier Name' }]
//    @UI.identification          : [{ position:20, label: 'Supplier Name' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Supplier Name'
//    key PartyName,
//
//    @UI.lineItem                : [{ position:30, label:'No Due' }]
//    @UI.identification          : [{ position:30, label:'No Due' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'No Due Amt'
//    sum( Amt_NotDue   ) as Amt_NotDue,
//
//    @UI.lineItem                : [{ position:40, label:'Amt 0-30 Days' }]
//    @UI.identification          : [{ position:40, label:'Amt 0-30 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 0-30 Days'
//    sum( Amt_0_30     ) as Amt_0_30,
//
//    @UI.lineItem                : [{ position:50, label:'Amt 31-60 Days' }]
//    @UI.identification          : [{ position:50, label:'Amt 31-60 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 31-60 Days'
//    sum( Amt_31_60    ) as Amt_31_60,
//
//    @UI.lineItem                : [{ position:60, label:'Amt 61-90 Days' }]
//    @UI.identification          : [{ position:60, label:'Amt 61-90 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 61-90 Days'
//    sum( Amt_61_90    ) as Amt_61_90,
//
//    @UI.lineItem                : [{ position:70, label:'Amt 91-120 Days' }]
//    @UI.identification          : [{ position:70, label:'Amt 91-120 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 91-120 Days'
//    sum( Amt_91_120   ) as Amt_91_120,
//
//    @UI.lineItem                : [{ position:80, label:'Amt 121-150 Days' }]
//    @UI.identification          : [{ position:80, label:'Amt 121-150 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 121-150 Days'
//    sum( Amt_121_150  ) as Amt_121_150,
//
//    @UI.lineItem                : [{ position:90, label:'Amt 151-180 Days' }]
//    @UI.identification          : [{ position:90, label:'Amt 151-180 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 151-180 Days'
//    sum( Amt_151_180  ) as Amt_151_180,
//
//    @UI.lineItem                : [{ position:100, label:'Amt 181-210 Days' }]
//    @UI.identification          : [{ position:100, label:'Amt 181-210 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt 181-210 Days'
//    sum( Amt_181_210  ) as Amt_181_210,
//
//    @UI.lineItem                : [{ position:110, label:'Amt Above 210 Days' }]
//    @UI.identification          : [{ position:110, label:'Amt Above 210 Days' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Amt Above 210 Days'
//    sum( Amt_210_Plus ) as Amt_210_Plus,
//
//    @UI.lineItem                : [{ position:120, label:'Total' }]
//    @UI.identification          : [{ position:120, label:'Total' }]
//    @Consumption.filter.hidden  : true
//    @Aggregation.default        : #SUM
//    @EndUserText.label          : 'Total'
//    sum( Amt_NotDue + Amt_0_30 + Amt_31_60 + Amt_61_90 + Amt_91_120
//       + Amt_121_150 + Amt_151_180 + Amt_181_210 + Amt_210_Plus ) as TotalOutstanding,
//
//    _Details
//}
//group by Supplier, CompanyCode, PartyName


@EndUserText.label: 'Data definition for Supplier Aging'
@UI: {
  headerInfo: {
    typeName: 'Supplier Aging Report',
    typeNamePlural: 'Supplier Aging Report',
    title: { value: 'Supplier' },
    description: { value: 'PartyName' }
  }
}
@AccessControl.authorizationCheck: #CHECK
@Metadata.ignorePropagatedAnnotations: true
@Consumption.semanticObject: 'SupplierAging'
define view entity ZI_SupplierAging
  with parameters AsOnDate : datum
  as select from ZI_AgingCalculation( AsOnDate: $parameters.AsOnDate )

  association [0..*] to ZI_SupplierAgingDetail as _Details
    on  $projection.Supplier    = _Details.Supplier
    and $projection.CompanyCode = _Details.CompanyCode
{
    @UI.facet                   : [
                           {
                             id :  'Supplier_aging_report',
                             purpose    :  #STANDARD,
                             type       :  #IDENTIFICATION_REFERENCE,
                             label      :  'Supplier Aging Report',
                             position   : 10 },
                           {
                             id :  'Document_details',
                             purpose    :  #STANDARD,
                             type       :  #LINEITEM_REFERENCE,
                             label      :  'Line Items',
                             position   : 20,
                             targetElement : '_Details' }
                         ]
    @UI.lineItem                : [{ position:10, label: 'Supplier' }]
    @UI.identification          : [{ position:10, label: 'Supplier' }]
    @UI.selectionField          : [{ position:20 }]
    @EndUserText.label          : 'Supplier'
    key Supplier,

    @UI.lineItem                : [{ position:15, label: 'Company Code' }]
    @UI.identification          : [{ position:15, label: 'Company Code' }]
    @UI.selectionField          : [{ position:11 }]
    @EndUserText.label          : 'Company Code'
    key CompanyCode,

    @UI.lineItem                : [{ position:20, label: 'Supplier Name' }]
    @UI.identification          : [{ position:20, label: 'Supplier Name' }]
    @Consumption.filter.hidden  : true
    @EndUserText.label          : 'Supplier Name'
    key PartyName,

    @UI.lineItem                : [{ position:30, label:'No Due' }]
    @UI.identification          : [{ position:30, label:'No Due' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'No Due Amt'
    sum( Amt_NotDue   ) as Amt_NotDue,

    @UI.lineItem                : [{ position:40, label:'Amt 0-30 Days' }]
    @UI.identification          : [{ position:40, label:'Amt 0-30 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 0-30 Days'
    sum( Amt_0_30     ) as Amt_0_30,

    @UI.lineItem                : [{ position:50, label:'Amt 31-45 Days' }]
    @UI.identification          : [{ position:50, label:'Amt 31-45 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 31-45 Days'
    sum( Amt_31_45    ) as Amt_31_45,

    @UI.lineItem                : [{ position:60, label:'Amt 46-60 Days' }]
    @UI.identification          : [{ position:60, label:'Amt 46-60 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 46-60 Days'
    sum( Amt_46_60    ) as Amt_46_60,

    @UI.lineItem                : [{ position:70, label:'Amt 61-90 Days' }]
    @UI.identification          : [{ position:70, label:'Amt 61-90 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 61-90 Days'
    sum( Amt_61_90    ) as Amt_61_90,

    @UI.lineItem                : [{ position:80, label:'Amt 91-120 Days' }]
    @UI.identification          : [{ position:80, label:'Amt 91-120 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 91-120 Days'
    sum( Amt_91_120   ) as Amt_91_120,

    @UI.lineItem                : [{ position:90, label:'Amt 121-150 Days' }]
    @UI.identification          : [{ position:90, label:'Amt 121-150 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 121-150 Days'
    sum( Amt_121_150  ) as Amt_121_150,

    @UI.lineItem                : [{ position:100, label:'Amt 151-180 Days' }]
    @UI.identification          : [{ position:100, label:'Amt 151-180 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 151-180 Days'
    sum( Amt_151_180  ) as Amt_151_180,

    @UI.lineItem                : [{ position:110, label:'Amt 181-210 Days' }]
    @UI.identification          : [{ position:110, label:'Amt 181-210 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt 181-210 Days'
    sum( Amt_181_210  ) as Amt_181_210,

    @UI.lineItem                : [{ position:120, label:'Amt Above 210 Days' }]
    @UI.identification          : [{ position:120, label:'Amt Above 210 Days' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Amt Above 210 Days'
    sum( Amt_210_Plus ) as Amt_210_Plus,

    @UI.lineItem                : [{ position:130, label:'Total' }]
    @UI.identification          : [{ position:130, label:'Total' }]
    @Consumption.filter.hidden  : true
    @Aggregation.default        : #SUM
    @EndUserText.label          : 'Total'
    sum( Amt_NotDue + Amt_0_30 + Amt_31_45 + Amt_46_60 + Amt_61_90 + Amt_91_120
       + Amt_121_150 + Amt_151_180 + Amt_181_210 + Amt_210_Plus ) as TotalOutstanding,

    _Details
}
group by Supplier, CompanyCode, PartyName
