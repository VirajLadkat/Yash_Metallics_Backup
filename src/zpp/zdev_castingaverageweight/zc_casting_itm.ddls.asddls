@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZCASTING_ITM000'
}
@AccessControl.authorizationCheck: #MANDATORY
define view entity ZC_CASTING_ITM
//  provider contract TRANSACTIONAL_QUERY
  as projection on ZR_CASTING_ITM
  association [1..1] to ZR_CASTING_ITM as _BaseEntity on $projection.UUID = _BaseEntity.UUID and $projection.Castweightdate = _BaseEntity.Castweightdate and $projection.Plant = _BaseEntity.Plant and $projection.Material = _BaseEntity.Material and $projection.Srno = _BaseEntity.Srno
{
  key UUID,
  key Castweightdate,
  key Plant,
  key Material,
  key Srno,
  Weight,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  Weightunit,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity,
  _Head : redirected to parent ZC_CASTING_HDR
}
