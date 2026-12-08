@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTHEAT_COMP'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_HEAT_COMP
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_HEAT_COMP
  association [1..1] to ZR_HEAT_COMP as _BaseEntity on $projection.PRODUCT1 = _BaseEntity.PRODUCT1
{
  key Product1,
  Plant1,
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
  Prodname1,
  @Consumption: {
    Valuehelpdefinition: [ {
      Entity.Element: 'UnitOfMeasure', 
      Entity.Name: 'I_UnitOfMeasureStdVH', 
      Useforvalidation: true
    } ]
  }
  Units1,
  _BaseEntity
}
