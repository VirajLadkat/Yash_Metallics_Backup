@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTCBO1'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_CBO1
  provider contract transactional_query
  as projection on ZR_CBO1
  association [1..1] to ZR_CBO1 as _BaseEntity on  $projection.Uiid = _BaseEntity.Uiid
                                               and $projection.Srno = _BaseEntity.Srno
{
  key Uiid,
  key Srno,
      Material,
      Plant,
      Operation,
      Workcenter,
      Cycletime,
      ProductionLine,
      LoadUnloadTime,
      uom,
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
