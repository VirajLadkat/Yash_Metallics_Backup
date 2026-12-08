@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
//@EndUserText: {
//  label: 'Heat No Details Consumption CDS'
//}
//@ObjectModel: {
//  sapObjectNodeType.name: 'ZHEAT'
//}
//@AccessControl.authorizationCheck: #NOT_REQUIRED

define root view entity ZC_HEAT_NO_DTLS
  provider contract transactional_query
  as projection on ZI_HEAT_NO_DTLS

  association [1..1] to ZI_HEAT_NO_DTLS as _BaseEntity
    on $projection.UUID = _BaseEntity.UUID

{
  key UUID,

      SerialNo1,
      Plant1,

      @Semantics.user.createdBy: true
      CreatedBy,

      @Semantics.systemDateTime.createdAt: true
      CreatedAt,

      @Semantics.user.localInstanceLastChangedBy: true
      LastChangedBy,

      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      LastChangedAt,

      ProductionOrderNo1,
      Date1,
      Material1,
      MaterialDesc1,
      HeatQty1,
      Units1,
      NoOfHeat1,
      HeatNo1,
      User1,
      Time1,
      HeatUnitConsumption1,
      Shift1,

      _BaseEntity

//      _Items1 : redirected to composition child ZC_HEAT_NO_CHDS
}
