@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel.sapObjectNodeType.name: 'ZDTDEPART_CBO'
@ObjectModel.dataCategory: #VALUE_HELP
@ObjectModel.representativeKey: 'Dept'
@ObjectModel.usageType.sizeCategory: #S
@ObjectModel.usageType.serviceQuality: #X
@ObjectModel.usageType.dataClass: #MASTER

@Search.searchable: true
@AccessControl.authorizationCheck: #NOT_REQUIRED


define root view entity ZC_DEPART_CBO
  provider contract transactional_query
  as projection on ZR_DEPART_CBO
  association [1..1] to ZR_DEPART_CBO as _BaseEntity on $projection.Dept = _BaseEntity.Dept
{

      @Search.defaultSearchElement: true
  key Dept,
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
      _BaseEntity
}
//
//@Metadata.allowExtensions: true
//@Metadata.ignorePropagatedAnnotations: true
//@EndUserText: { label: '###GENERATED Core Data Service Entity' }
//@ObjectModel: { sapObjectNodeType.name: 'ZDTDEPART_CBO' }
//@AccessControl.authorizationCheck: #MANDATORY
//@ObjectModel.dataCategory: #VALUE_HELP
//@Search.searchable: true
//
//define root view entity ZC_DEPART_CBO
//  provider contract transactional_query
//  as projection on ZR_DEPART_CBO
//  association [1..1] to ZR_DEPART_CBO as _BaseEntity on $projection.Dept = _BaseEntity.Dept
//{
//  @Search.defaultSearchElement: true
//  @Search.fuzzinessThreshold: 0.8
//  key Dept,
//
//  @Semantics: { systemDateTime.createdAt: true }
//  Createdat,
//
//  @Semantics: { user.createdBy: true }
//  Createdby,
//
//  @Semantics: { user.localInstanceLastChangedBy: true }
//  Lastchangedby,
//
//  @Semantics: { systemDateTime.localInstanceLastChangedAt: true }
//  Lastchangedat,
//
//  _BaseEntity
//}
