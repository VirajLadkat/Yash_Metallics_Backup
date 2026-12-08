@EndUserText.label: 'Delivery Status Value Help'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS

define view entity ZI_DeliveryTypeVH
  as select from I_CalendarDate
{
  key cast( 'Sales' as abap.char(20) ) as StatusText
//      cast( 'S' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date

union all

select from I_CalendarDate
{
  key cast( 'CR Return' as abap.char(20) ) as StatusText
//      cast( 'CR' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date

union all

select from I_CalendarDate
{
  key cast( 'MR Return' as abap.char(20) ) as StatusText
//      cast( 'MR' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date

union all

select from I_CalendarDate
{
  key cast( 'As Cast' as abap.char(20) ) as StatusText
//      cast( 'AC' as abap.char(1) ) as StatusCode
}
where CalendarDate = $session.system_date
