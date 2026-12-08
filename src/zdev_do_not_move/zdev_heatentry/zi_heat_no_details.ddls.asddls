@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Heat NO Details Parent'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity ZI_HEAT_NO_DETAILS
  as select from zheat_no_details

//  composition [0..*] of ZI_HEAT_NODETAIL_C as _Items
{
      @UI.hidden: true
  key uuid                 as UUID,
//  @UI.hidden: true
       id                   as ID,
      serialno1            as SerialNo1,
      plant1               as Plant1,
      @Semantics.user.createdBy: true
      createdby            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      createdat            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby        as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat        as LastChangedAt,
      productionorderno1   as ProductionOrderNo1,
      date1                as Date1,
      material1            as Material1,
      materialdesc1        as MaterialDesc1,
      heatqty1             as HeatQty1,
      units1               as Units1,
      noofheat1            as NoOfHeat1,
      heatno1              as HeatNo1,
      user1                as User1,
      time1                as Time1,
      heatunitconsumption1 as HeatUnitConsumption1,
      shift1               as Shift1

//      _Items
}
