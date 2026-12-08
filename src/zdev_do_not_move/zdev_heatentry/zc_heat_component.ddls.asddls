@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZHEAT_COMPONENT'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_HEAT_COMPONENT
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_HEAT_COMPONENT
  association [1..1] to ZR_HEAT_COMPONENT as _BaseEntity on $projection.UUID = _BaseEntity.UUID
{
  key UUID,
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
  Product1,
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
