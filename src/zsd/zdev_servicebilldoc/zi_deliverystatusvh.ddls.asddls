@EndUserText.label: 'Delivery Status Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_DeliveryStatusVH
  as select from I_CalendarDate
{
  key cast( 'Billing Completed' as abap.char(20) ) as StatusText
//      cast( 'C' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date

union all

select from I_CalendarDate
{
  key cast( 'Billing Pending' as abap.char(20) ) as StatusText
//      cast( 'P' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date

union all

select from I_CalendarDate
{
  key cast( 'Billing Not Relevant' as abap.char(20) ) as StatusText
//      cast( 'N' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date
