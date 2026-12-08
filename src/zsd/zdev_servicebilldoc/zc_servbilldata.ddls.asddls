@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZSERVBILLDATA'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_SERVBILLDATA
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_SERVBILLDATA
  association [1..1] to ZR_SERVBILLDATA as _BaseEntity on $projection.SERVICEORDER = _BaseEntity.SERVICEORDER and $projection.DELIVERYNO = _BaseEntity.DELIVERYNO and $projection.BILLINGDOCUMENT = _BaseEntity.BILLINGDOCUMENT
{
  key Serviceorder,
  key Deliveryno,
  key Billingdocument,
  Customer,
  Material,
  Orderdate,
  Billingdate,
  Orderquantity,
  Orderquantityunit,
  Billingqty,
  @Semantics: {
    User.Createdby: true
  }
  Createdby,
  @Semantics: {
    Systemdatetime.Createdat: true
  }
  Createdat,
  @Semantics: {
    User.Localinstancelastchangedby: true
  }
  Lastchangedby,
  @Semantics: {
    Systemdatetime.Localinstancelastchangedat: true
  }
  Lastchangedat,
  @Semantics: {
    Systemdatetime.Lastchangedat: true
  }
  Locallastchangedat,
  _BaseEntity
}
