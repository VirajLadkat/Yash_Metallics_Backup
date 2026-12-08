@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZSERVBILLDATA'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_SERVBILLDATA
  as select from ZDT_SERVBILLDATA
{
  key serviceorder as Serviceorder,
  key deliveryno as Deliveryno,
  key billingdocument as Billingdocument,
  customer as Customer,
  material as Material,
  orderdate as Orderdate,
  billingdate as Billingdate,
  orderquantity as Orderquantity,
  orderquantityunit as Orderquantityunit,
  billingqty as Billingqty,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  @Semantics.systemDateTime.lastChangedAt: true
  locallastchangedat as Locallastchangedat
}
