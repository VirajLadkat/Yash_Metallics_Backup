@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cancel IRN Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CANCELIRN
  as select from ZI_IRNEWAYBILL_APICALL as a
{
  key a.Actionname,
      a.Invoice,
      a.Irn,
      a.Postingdate as CancelledDate,
      a.Postingtime as CancelledTime,
      a.CancelCode,
      a.CancelRemark
}
where
      a.Actionname = 'CANCELIRN'
  and a.Status     = 'S'
