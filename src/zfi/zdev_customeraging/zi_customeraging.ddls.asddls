//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Data definition for Customer Aging'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_CustomerAging as select from data_source_name
//{
//    
//}

//@EndUserText.label: 'Data definition for Customer Aging'
//@UI: {
//  headerInfo: {
//    typeName: 'Customer Aging Report',
//    typeNamePlural: 'Customer Aging Report',
//    title: { value: 'Customer' },
//    description: { value: 'customer' }
//  }
//}
//@AccessControl.authorizationCheck: #CHECK
//@Metadata.ignorePropagatedAnnotations: true
//@Consumption.semanticObject: 'CustomerAging'
//define view entity  ZI_CustomerAging
//with parameters AsOnDate: datum 
////as select from ZCUST_AGEING1( AsOnDate: $parameters.AsOnDate )
//as select from ZI_CustomerAgingCalculation( AsOnDate: $parameters.AsOnDate )
//{
//    @UI.facet                   : [
//                           {
//                             id :  'Customer_aging_report',
//                             purpose    :  #STANDARD,
//                             type       :  #IDENTIFICATION_REFERENCE,
//                             label      :  'Customer Aging Report',
//                             position   : 10 }
//                         ]
//    @UI.lineItem                : [{ position:10, label: 'Customer' }]
//    @UI.identification          : [{ position:10, label: 'Customer' }]
//    @UI.selectionField          : [{ position:20 }]
//    @EndUserText.label          : 'Customer'
//    key Customer,
//    
//    @UI.lineItem                : [{ position:20, label: 'Customer Name' }]
//    @UI.identification          : [{ position:20, label: 'Customer Name' }]
//    @Consumption.filter.hidden  : true
//    @EndUserText.label          : 'Customer Name'
//    key PartyName,
//    
//     @UI.selectionField: [{ position: 11 }]
//    @EndUserText.label: 'Company Code'
//    key CompanyCode,
//    
//    @UI.selectionField: [{ position: 15 }]
//    @EndUserText.label: 'Plant'
//    key Plant,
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
////    @UI.lineItem                : [{ position:50, label:'Amt 31-60 Days' }]
////    @UI.identification          : [{ position:50, label:'Amt 31-60 Days' }]
////    @Consumption.filter.hidden  : true
////    @EndUserText.label          : 'Amt 31-60 Days'
////    sum( Amt_31_60    ) as Amt_31_60,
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
//group by CompanyCode, Plant, Customer, PartyName


@EndUserText.label: 'Data definition for Customer Aging'
@UI: {
    headerInfo: {
        typeName: 'Customer Aging Report',
        typeNamePlural: 'Customer Aging Report',
        title: { value: 'Customer' },
        description: { value: 'PartyName' }
    }
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.ignorePropagatedAnnotations: true
@Consumption.semanticObject: 'CustomerAging'

define view entity ZI_CustomerAging
    with parameters AsOnDate : datum

    as select from ZI_CustomerAgingCalculation( AsOnDate: $parameters.AsOnDate )

    association [0..*] to ZI_CustomerAgingDetail as _Details
        on  $projection.Customer    = _Details.Customer
        and $projection.CompanyCode = _Details.CompanyCode
{
    @UI.facet: [
        {
            id: 'CustomerAgingReport',
            purpose: #STANDARD,
            type: #IDENTIFICATION_REFERENCE,
            label: 'Customer Aging Report',
            position: 10
        },
        {
            id: 'CustomerDocumentDetails',
            purpose: #STANDARD,
            type: #LINEITEM_REFERENCE,
            label: 'Line Items',
            position: 20,
            targetElement: '_Details'
        }
    ]

    @UI.lineItem: [{ position: 10, label: 'Customer' }]
    @UI.identification: [{ position: 10, label: 'Customer' }]
    @UI.selectionField: [{ position: 20 }]
    @EndUserText.label: 'Customer'
    key Customer,

    @UI.lineItem: [{ position: 15, label: 'Company Code' }]
    @UI.identification: [{ position: 15, label: 'Company Code' }]
    @UI.selectionField: [{ position: 11 }]
    @EndUserText.label: 'Company Code'
    key CompanyCode,

    @UI.lineItem: [{ position: 20, label: 'Customer Name' }]
    @UI.identification: [{ position: 20, label: 'Customer Name' }]
    @Consumption.filter.hidden: true
    @EndUserText.label: 'Customer Name'
    key PartyName,

    @UI.lineItem: [{ position: 25, label: 'Plant' }]
    @UI.identification: [{ position: 25, label: 'Plant' }]
    @UI.selectionField: [{ position: 15 }]
    @EndUserText.label: 'Plant'
    key Plant,

    @UI.lineItem: [{ position: 30, label: 'No Due' }]
    @UI.identification: [{ position: 30, label: 'No Due' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'No Due Amt'
    sum( Amt_NotDue ) as Amt_NotDue,

    @UI.lineItem: [{ position: 40, label: 'Amt 0-30 Days' }]
    @UI.identification: [{ position: 40, label: 'Amt 0-30 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 0-30 Days'
    sum( Amt_0_30 ) as Amt_0_30,

    @UI.lineItem: [{ position: 50, label: 'Amt 31-45 Days' }]
    @UI.identification: [{ position: 50, label: 'Amt 31-45 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 31-45 Days'
    sum( Amt_31_45 ) as Amt_31_45,

    @UI.lineItem: [{ position: 60, label: 'Amt 46-60 Days' }]
    @UI.identification: [{ position: 60, label: 'Amt 46-60 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 46-60 Days'
    sum( Amt_46_60 ) as Amt_46_60,

    @UI.lineItem: [{ position: 70, label: 'Amt 61-90 Days' }]
    @UI.identification: [{ position: 70, label: 'Amt 61-90 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 61-90 Days'
    sum( Amt_61_90 ) as Amt_61_90,

    @UI.lineItem: [{ position: 80, label: 'Amt 91-120 Days' }]
    @UI.identification: [{ position: 80, label: 'Amt 91-120 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 91-120 Days'
    sum( Amt_91_120 ) as Amt_91_120,

    @UI.lineItem: [{ position: 90, label: 'Amt 121-150 Days' }]
    @UI.identification: [{ position: 90, label: 'Amt 121-150 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 121-150 Days'
    sum( Amt_121_150 ) as Amt_121_150,

    @UI.lineItem: [{ position: 100, label: 'Amt 151-180 Days' }]
    @UI.identification: [{ position: 100, label: 'Amt 151-180 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 151-180 Days'
    sum( Amt_151_180 ) as Amt_151_180,

    @UI.lineItem: [{ position: 110, label: 'Amt 181-210 Days' }]
    @UI.identification: [{ position: 110, label: 'Amt 181-210 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt 181-210 Days'
    sum( Amt_181_210 ) as Amt_181_210,

    @UI.lineItem: [{ position: 120, label: 'Amt Above 210 Days' }]
    @UI.identification: [{ position: 120, label: 'Amt Above 210 Days' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Amt Above 210 Days'
    sum( Amt_210_Plus ) as Amt_210_Plus,

    @UI.lineItem: [{ position: 130, label: 'Total' }]
    @UI.identification: [{ position: 130, label: 'Total' }]
    @Consumption.filter.hidden: true
    @Aggregation.default: #SUM
    @EndUserText.label: 'Total Outstanding'
    sum( Amt_NotDue + Amt_0_30 + Amt_31_45 + Amt_46_60 + Amt_61_90 + Amt_91_120
       + Amt_121_150 + Amt_151_180 + Amt_181_210 + Amt_210_Plus ) as TotalOutstanding,

    _Details
}
group by
    Customer,
    CompanyCode,
    PartyName,
    Plant
