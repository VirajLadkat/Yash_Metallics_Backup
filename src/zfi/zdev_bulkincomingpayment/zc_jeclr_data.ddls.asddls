@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZJECLR_DATA'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_JECLR_DATA
  provider contract transactional_query
  as projection on ZR_JECLR_DATA
  association [1..1] to ZR_JECLR_DATA as _BaseEntity on $projection.Companycode = _BaseEntity.Companycode and $projection.UUID = _BaseEntity.UUID and $projection.Journalentry = _BaseEntity.Journalentry
{
  key Companycode,
  key UUID,
  key Journalentry,
  Customer,
  Clearingstatus,
  Assignment,
  Journalentrydate,
  Journalentrytype,
  Specialglindicator,
  DueDate,
  @Semantics: {
    amount.currencyCode: 'Currencycode'
  }
  Amount,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'Currency', 
      entity.name: 'I_CurrencyStdVH', 
      useForValidation: true
    } ]
  }
  Currencycode,
  Clearingjournalentry,
  Companyname,
  Journalentrycreatedby,
  Originalreference,
  ClearingText,
  Clearingdate,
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
   /* Associations */
  _InvoiceItems: redirected to composition child ZC_INVOICEITEMS
}
