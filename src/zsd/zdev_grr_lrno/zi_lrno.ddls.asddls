@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'LR_No Database Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LRNO as select from zdt_lrno
{
    key uuid as Uuid,
    invoicenumber as Invoicenumber,
    invoicedate as Invoicedate,
    lrnumber as Lrnumber,
    lrdate as Lrdate,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat
}
