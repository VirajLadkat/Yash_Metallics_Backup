@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTREMARK_TECH'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_REMARK_TECH
  as select from ZDT_REMARK_TECH
{
  key reservation_document as ReservationDocument,
  key reservation_item as ReservationItem,
  dept as Dept,
  machine as Machine,
  remark as Remark,
  technical_specification as TechnicalSpecification,
  consumption,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat
}
