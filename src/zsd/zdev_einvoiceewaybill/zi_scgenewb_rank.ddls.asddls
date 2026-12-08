@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SubCon Latest EWB'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SCGENEWB_RANK
  as select from ZI_IRNEWAYBILL_APICALL
{
  key Actionname,
  key Invoice,
      max( Createdat ) as MaxCreatedat
}
where
      Actionname = 'GENEWAYBILL'
  and Status     = 'S'

group by
  Actionname,
  Invoice
