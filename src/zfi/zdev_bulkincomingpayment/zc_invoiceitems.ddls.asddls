@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZINVOICEITEMS'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_INVOICEITEMS
//  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_INVOICEITEMS
  association [1..1] to ZR_INVOICEITEMS as _BaseEntity on $projection.Companycode = _BaseEntity.Companycode and $projection.UUID = _BaseEntity.UUID and $projection.Journalentry = _BaseEntity.Journalentry and $projection.InvoiceNumber = _BaseEntity.InvoiceNumber
//define view entity ZC_INVOICEITEMS
//  as projection on ZR_INVOICEITEMS
//  association [1..1] to ZR_INVOICEITEMS as _BaseEntity

{
  key Companycode,
  key UUID,
  key Journalentry,
  key InvoiceNumber,
  InvoiceItem,
  GrossAmount,
  TdsAmount,
  NetAmount,
  RoundOffAmount,
  DiscountAmount,
  JournalEntryDate1,
  DueDate1,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity,
   /* Association */
    _Head : redirected to parent ZC_JECLR_DATA
}
