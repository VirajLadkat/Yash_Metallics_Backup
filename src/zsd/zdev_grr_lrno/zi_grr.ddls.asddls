@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'GRR Database Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GRR as select from zdt_grr
{
    key uuid as Uuid,
    invoicenumber as Invoicenumber,
    invoicedate as Invoicedate,
    grrnumber as Grrnumber,
    grrdate as Grrdate,
    grrqty as Grrqty,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat
}
