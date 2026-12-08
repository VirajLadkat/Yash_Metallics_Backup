@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Cancel Eway Bill Details'
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZI_CANCELEWB
  as select from ZI_IRNEWAYBILL_APICALL
{
  key Actionname,
  key Invoice,
      Irn,
      Ewaybillno,
      Postingdate  as EWBCancelDate,
      Postingtime  as EWBCancelTime,
      CancelCode   as EWBCancelCode,
      CancelRemark as EWBCancelRemark
}
where
      Status     = 'S'
  and Actionname = 'CANCELEWB'
