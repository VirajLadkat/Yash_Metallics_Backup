@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Latest Vehicle Update data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SCVEHUPD_RANK
  as select from ZI_IRNEWAYBILL_APICALL
{
  Actionname,
  Invoice,
  max( Createdat ) as MaxCreatedat
}
where
      Actionname = 'VEHEWB'
  and Status     = 'S'
group by
  Actionname,
  Invoice
