@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ASN Database Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_ASN as select from zdt_asn
{
    key uuid as Uuid,
    key invoicenumber as Invoicenumber,
    invoicedate as Invoicedate,
    amount as Amount,
    asnno as Asnno,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat
}
