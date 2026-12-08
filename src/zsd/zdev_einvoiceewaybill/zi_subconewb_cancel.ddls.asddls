@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'SubCon EWB Cancel Details'
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZI_SUBCONEWB_CANCEL
  as select from ZI_IRNEWAYBILL_APICALL
{
  key Actionname,
  key Invoice,
      Ewaybillno,
      Postingdate  as SCEWBCancelDate,
      Postingtime  as SCEWBCancelTime,
      CancelCode   as SCEWBCancelCode,
      CancelRemark as SCEWBCancelRemark
}
where
      Actionname = 'CANEWB'
  and Status     = 'S'
