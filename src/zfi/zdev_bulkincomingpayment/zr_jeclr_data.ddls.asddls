@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZJECLR_DATA'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_JECLR_DATA
  as select from zdt_jeclr_data
  
  composition [0..*] of ZR_INVOICEITEMS as _InvoiceItems
{
  key companycode as Companycode,
  key uuid as UUID,
  key journalentry as Journalentry,
  customer as Customer,
  clearingstatus as Clearingstatus,
  assignment as Assignment,
  journalentrydate as Journalentrydate,
  journalentrytype as Journalentrytype,
  specialglindicator as Specialglindicator,
  due_date as DueDate,
  @Semantics.amount.currencyCode: 'Currencycode'
  amount as Amount,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_CurrencyStdVH', 
    entity.element: 'Currency', 
    useForValidation: true
  } ]
  currencycode as Currencycode,
  clearingjournalentry as Clearingjournalentry,
  companyname as Companyname,
  journalentrycreatedby as Journalentrycreatedby,
  originalreference as Originalreference,
  clearingtext as ClearingText,
  clearingdate as Clearingdate,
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
  
  _InvoiceItems
}
