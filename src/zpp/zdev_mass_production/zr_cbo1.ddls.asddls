@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTCBO1'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_CBO1
  as select from zdt_cbo1
{
  key uiid           as Uiid,
  key srno           as Srno,
      material       as Material,
      plant          as Plant,
      operation      as Operation,
      workcenter     as Workcenter,
      cycletime      as Cycletime,
      productionline as ProductionLine,
      loadunloadtime as LoadUnloadTime,
      uom,
      @Semantics.systemDateTime.createdAt: true
      createdat      as Createdat,
      @Semantics.user.createdBy: true
      createdby      as Createdby,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby  as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat  as Lastchangedat
}
