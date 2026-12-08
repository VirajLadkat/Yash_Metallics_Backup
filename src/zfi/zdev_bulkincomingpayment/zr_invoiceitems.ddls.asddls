@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZINVOICEITEMS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_INVOICEITEMS
  as select from zdt_invoiceitems
  
    association to parent ZR_JECLR_DATA as _Head on _Head.UUID = $projection.UUID
  and _Head.Companycode = $projection.Companycode
  and _Head.Journalentry = $projection.Journalentry
  
{
  key companycode as Companycode,
  key uuid as UUID,
  key journalentry as Journalentry,
  key invoice_number as InvoiceNumber,
  invoice_item as InvoiceItem,
  gross_amount as GrossAmount,
  tds_amount as TdsAmount,
  net_amount as NetAmount,
  roundoff_amount as RoundOffAmount,
  discountamount as DiscountAmount,
  journalentrydate1 as JournalEntryDate1,
  duedate1      as DueDate1,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  locallastchangedat as Locallastchangedat,
  _Head
}
