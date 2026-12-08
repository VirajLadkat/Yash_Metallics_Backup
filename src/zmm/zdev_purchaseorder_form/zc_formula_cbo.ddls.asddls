@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTFORMULA_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_FORMULA_CBO
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_FORMULA_CBO
  association [1..1] to ZR_FORMULA_CBO as _BaseEntity on $projection.MATERIALNAME = _BaseEntity.MATERIALNAME and $projection.PLANT = _BaseEntity.PLANT
{
  key MaterialName,
  key Plant,
  Formula,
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
