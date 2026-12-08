@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGST_TAX_RATE'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_GST_TAX_RATE
  as select from zdt_gst_tax_rate
{
  key taxcode                  as Taxcode,
      tax_code_description     as TaxCodeDescription,
      igst                     as Igst,
      sgst                     as Sgst,
      cgst                     as Cgst,
      tds                      as TDS,
      rcmapplicable            as IsRCMApplicable,
      withholdingtaxapplicable as IsWITApplicable,
      @Semantics.user.createdBy: true
      createdby                as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat                as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby            as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat            as Lastchangedat,
      @Semantics.systemDateTime.lastChangedAt: true
      locallastchangedat       as Locallastchangedat
}
