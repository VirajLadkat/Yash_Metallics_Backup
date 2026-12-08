@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Generate IRN details'
@Metadata.ignorePropagatedAnnotations: true
/*+[hideWarning] { "IDS" : [ "KEY_CHECK" ]  } */
define view entity ZI_GENERATE_IRN
  as select from ZI_IRNEWAYBILL_APICALL as a
{
  key Actionname,
      Irn,
      Invoice,
      Ackno,
      Postingdate as AckDate,
      Postingtime as AckTime,
      Signedqrcode
}
where
      a.Actionname = 'GENERATEIRN'
  and a.Status     = 'S'
