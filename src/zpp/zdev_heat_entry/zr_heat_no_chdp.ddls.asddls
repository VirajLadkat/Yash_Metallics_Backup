//@AccessControl.authorizationCheck: #MANDATORY
//@Metadata.allowExtensions: true
//@ObjectModel.sapObjectNodeType.name: 'ZDTHEAT_NO_CHDP'
//@EndUserText.label: '###GENERATED Core Data Service Entity'
//define view entity ZR_HEAT_NO_CHDP
//  as select from zdt_heat_no_chdp
//  
//association to parent ZR_HEAT_NO_DTLP as _Head
//    on _Head.UUID = $projection.UUID
//  
//  
//{
//  key uuid as UUID,
//  key cuuid as Cuuid,
//  serialno1 as Serialno1,
//  chargemixcomponent1 as Chargemixcomponent1,
//  storagelocation as Storagelocation,
//  cmixcompdesc1 as Cmixcompdesc1,
//  componentqty1 as Componentqty1,
//  componentunit1 as Componentunit1,
//  @Semantics.user.createdBy: true
//  created_by as CreatedBy,
//  @Semantics.systemDateTime.createdAt: true
//  created_at as CreatedAt,
//  @Semantics.user.lastChangedBy: true
//  last_changed_by as LastChangedBy,
//  @Semantics.systemDateTime.lastChangedAt: true
//  last_changed_at as LastChangedAt,
//  
//  _Head
//}


@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTHEAT_NO_CHDP'
@EndUserText.label: 'Heat No Child Components'

define view entity ZR_HEAT_NO_CHDP
  as select from zdt_heat_no_chdp

  association to parent ZR_HEAT_NO_DTLP as _Head
    on $projection.UUID = _Head.UUID
{
  key uuid                 as UUID,
  key cuuid                as Cuuid,
      serialno1            as Serialno1,
      chargemixcomponent1  as Chargemixcomponent1,
      storagelocation      as Storagelocation,
      cmixcompdesc1        as Cmixcompdesc1,
      componentqty1        as Componentqty1,
      componentunit1       as Componentunit1,

      @Semantics.user.createdBy: true
      created_by            as CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,

      @Semantics.user.lastChangedBy: true
      last_changed_by       as LastChangedBy,

      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,

      _Head
}
