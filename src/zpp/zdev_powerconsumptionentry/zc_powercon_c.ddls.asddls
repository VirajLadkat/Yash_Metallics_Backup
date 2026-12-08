//@Metadata.allowExtensions: true
//@Metadata.ignorePropagatedAnnotations: true
//@Endusertext: {
//  Label: '###GENERATED Core Data Service Entity'
//}
//@Objectmodel: {
//  Sapobjectnodetype.Name: 'ZDTPOWERCON_C'
//}
//@AccessControl.authorizationCheck: #MANDATORY
//define root view entity ZC_POWERCON_C
//  provider contract TRANSACTIONAL_QUERY
//  as projection on ZR_POWERCON_C
//  association [1..1] to ZR_POWERCON_C as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.PLANT = _BaseEntity.PLANT and $projection.DATE1 = _BaseEntity.DATE1 and $projection.SHIFT = _BaseEntity.SHIFT
//{
//  key UUID,
//  key Plant,
//  key Date1,
//  key Shift,
//  Furnace,
//  @Semantics: {
//    User.Createdby: true
//  }
//  Createdby,
//  @Semantics: {
//    Systemdatetime.Createdat: true
//  }
//  Createdat,
//  @Semantics: {
//    User.Lastchangedby: true
//  }
//  Lastchangedby,
//  @Semantics: {
//    Systemdatetime.Lastchangedat: true
//  }
//  Lastchangedat,
//  _BaseEntity,
//   _Head: redirected to parent ZC_POWERCON_P
//}
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
@ObjectModel.sapObjectNodeType.name: 'ZDTPOWERCON_C'
@AccessControl.authorizationCheck: #MANDATORY

define view entity ZC_POWERCON_C
  as projection on ZR_POWERCON_C
  
   association [1..1] to ZR_POWERCON_C as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Plant = _BaseEntity.Plant and $projection.Date1 = _BaseEntity.Date1 and $projection.Shift = _BaseEntity.Shift
{
  key UUID,
  key Plant,
  key Date1,
  key Shift,

  key Furnace,

  @Semantics.user.createdBy: true
  Createdby,

  @Semantics.systemDateTime.createdAt: true
  Createdat,

  @Semantics.user.lastChangedBy: true
  Lastchangedby,

  @Semantics.systemDateTime.lastChangedAt: true
  Lastchangedat,

  _BaseEntity,
  _Head : redirected to parent ZC_POWERCON_P
}
