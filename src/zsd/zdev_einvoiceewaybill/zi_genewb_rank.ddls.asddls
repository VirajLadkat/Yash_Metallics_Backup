@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'EWayBill Ranked by Latest'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GENEWB_RANK
  as select from ZI_IRNEWAYBILL_APICALL as a
{
  key a.Invoice,
  key a.Irn,
      max( a.Createdat ) as MaxCreatedat
}
where
      a.Status     = 'S'
  and a.Actionname = 'GENERATEEWB'
group by
  a.Invoice,
  a.Irn
