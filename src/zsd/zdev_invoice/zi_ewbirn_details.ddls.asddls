@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Ewaybill IRN Details Data Definition'
@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_EwbIRN_Details
//  as select from    ZI_GENERATE_IRN      as irn
//  
//    left outer join ZI_CANCELIRN         as cirn on  cirn.Irn     = irn.Irn
//                                                 and cirn.Invoice = irn.Invoice
//                                                 and cirn.CancelledDate is not null
//
//    inner join      ZI_GENERATE_EWAYBILL as eway on  eway.Invoice = irn.Invoice
//                                                 and eway.Irn     = irn.Irn
//
//    left outer join ZI_CANCELEWB         as cewb on  cewb.Invoice    = irn.Invoice
//                                                 and cewb.Irn        = irn.Irn
//                                                 and cewb.Ewaybillno = eway.Ewaybillno
//                                                 and cewb.EWBCancelDate is not null 
//{
//  key irn.Actionname,
//  key irn.Invoice,
//      irn.Irn,
//      irn.Ackno,
//      
//      case when cirn.CancelledDate is not null then '00000000' else irn.AckDate end as AckDate,
//      case when cirn.CancelledDate is not null then '000000' else irn.AckTime end as AckTime,
//      irn.Signedqrcode,
//      
//      cirn.CancelledDate,
//      
//      case when cewb.EWBCancelDate is not null then '' else eway.Ewaybillno end as Ewaybillno,
//      case when cewb.EWBCancelDate is not null then '00000000' else eway.EwayBillDate end as EwayBillDate,
//      case when cewb.EWBCancelDate is not null then '000000' else eway.EwayBillTime end as EwayBillTime,
//      case when cewb.EWBCancelDate is not null then '00000000' else eway.Ewaybillvalidtilldate end as Ewaybillvalidtilldate,
//      case when cewb.EWBCancelDate is not null then '000000' else eway.Ewaybillvalidtilltime end as Ewaybillvalidtilltime,
//     
//      cewb.EWBCancelDate
//}
//where
//  not ( cirn.CancelledDate is not null and cewb.EWBCancelDate is not null )



define view entity ZI_EwbIRN_Details
  as select from    ZI_GENERATE_IRN      as irn
  
    left outer join ZI_CANCELIRN         as cirn on  cirn.Irn     = irn.Irn
                                                 and cirn.Invoice = irn.Invoice
                                                 and cirn.CancelledDate is not null

    -- Changed back to LEFT OUTER JOIN to keep IRN data visible when Ewaybill is not generated
    left outer join ZI_GENERATE_EWAYBILL as eway on  eway.Invoice = irn.Invoice
                                                 and eway.Irn     = irn.Irn

    left outer join ZI_CANCELEWB         as cewb on  cewb.Invoice    = irn.Invoice
                                                 and cewb.Irn        = irn.Irn
                                                 and cewb.Ewaybillno = eway.Ewaybillno
                                                 and cewb.EWBCancelDate is not null 
{
  key irn.Actionname,
  key irn.Invoice,
      irn.Irn,
      irn.Ackno,
      
      case when cirn.CancelledDate is not null then '00000000' else irn.AckDate end as AckDate,
      case when cirn.CancelledDate is not null then '000000' else irn.AckTime end as AckTime,
      irn.Signedqrcode,
      
      cirn.CancelledDate,
      
      case when cewb.EWBCancelDate is not null then '' else eway.Ewaybillno end as Ewaybillno,
      case when cewb.EWBCancelDate is not null then '00000000' else eway.EwayBillDate end as EwayBillDate,
      case when cewb.EWBCancelDate is not null then '000000' else eway.EwayBillTime end as EwayBillTime,
      case when cewb.EWBCancelDate is not null then '00000000' else eway.Ewaybillvalidtilldate end as Ewaybillvalidtilldate,
      case when cewb.EWBCancelDate is not null then '000000' else eway.Ewaybillvalidtilltime end as Ewaybillvalidtilltime,
     
      cewb.EWBCancelDate
}
where
  -- Rule 1: Always show the row if only IRN is generated (Ewaybill is completely empty/not generated)
  eway.Ewaybillno is null
  
  -- Rule 2: If Ewaybill is generated, only show it if BOTH are not cancelled
  or not ( cirn.CancelledDate is not null and cewb.EWBCancelDate is not null )
