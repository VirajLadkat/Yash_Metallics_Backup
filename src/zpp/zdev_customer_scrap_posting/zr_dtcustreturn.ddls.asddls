@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCUSTRETURN'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTCUSTRETURN
  as select from ZDT_CUSTRETURN
{
  key uiid as Uiid,
  key salesdocument as Salesdocument,
  key salesdocumentitem as Salesdocumentitem,
  key inspectionlot as Inspectionlot,
  customer as Customer,
  customername as Customername,
  plant as Plant,
  product as Product,
  productdes as Productdes,
  orderquantity as Orderquantity,
  date1 as Date1,
  storagelocation as Storagelocation,
  description as Description,
  materialdocument as Materialdocument,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
