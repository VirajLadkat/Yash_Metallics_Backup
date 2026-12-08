@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTDISPMEMO_ITM'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_DISPMEMO_ITM
  as select from zdt_dispmemo_itm

  association to parent ZR_DISPMEMO_CBO as _header on $projection.UUID = _header.MenUUID
  composition [0..*] of ZR_DISPMEMO_PRC as _process
{
  key uuid          as UUID,
  key itm_uuid      as ItmUUID,
      item_no       as ItemNo,
      material      as Material,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      uom           as UOM,
      @Semantics.quantity.unitOfMeasure: 'UOM'
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      stock         as Stock,
      @Semantics.quantity.unitOfMeasure: 'UOM'
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      issued_qty    as IssuedQty,
      @Semantics.user.createdBy: true
      createdby     as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat     as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat as Lastchangedat,
      _header,
      _process
}
