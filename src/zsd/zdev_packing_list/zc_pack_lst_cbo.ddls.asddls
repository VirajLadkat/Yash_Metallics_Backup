@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@Endusertext: {
  Label: '###GENERATED Core Data Service Entity'
}
@Objectmodel: {
  Sapobjectnodetype.Name: 'ZDTPACK_LST_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_PACK_LST_CBO
  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_PACK_LST_CBO
  association [1..1] to ZR_PACK_LST_CBO as _BaseEntity on $projection.BOXNAME = _BaseEntity.BOXNAME
{
  key Boxname,
  BoxWidth,
  BoxHeight,
  BoxLength,
  BoxWeight,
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
