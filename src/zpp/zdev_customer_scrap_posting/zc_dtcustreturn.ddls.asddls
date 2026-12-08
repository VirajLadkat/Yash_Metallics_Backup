@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTCUSTRETURN'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTCUSTRETURN
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_DTCUSTRETURN
  association [1..1] to ZR_DTCUSTRETURN as _BaseEntity on $projection.UIID = _BaseEntity.UIID and $projection.SALESDOCUMENT = _BaseEntity.SALESDOCUMENT and $projection.SALESDOCUMENTITEM = _BaseEntity.SALESDOCUMENTITEM and $projection.INSPECTIONLOT = _BaseEntity.INSPECTIONLOT
{
  key Uiid,
  key Salesdocument,
  key Salesdocumentitem,
  key Inspectionlot,
  Customer,
  Customername,
  Plant,
  Product,
  Productdes,
  Orderquantity,
  Date1,
  Storagelocation,
  Description,
  Materialdocument,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  Createdat,
  @Semantics: {
    User.Createdby: true
  }
  Createdby,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  Lastchangedby,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Lastchangedat,
  _BaseEntity
}
