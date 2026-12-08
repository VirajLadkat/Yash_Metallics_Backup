@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTSAVEBOXINV'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTSAVEBOXINV
  as select from zdt_saveboxinv

  composition [0..*] of ZR_SAVEBOXINV_C as _childs

{
  key uuid          as UUID,
  key invoice       as Invoice,
      item          as ItemNO,
      material_name as MaterialName,
      uom           as UOM,
      netweight     as NetWeight,
      grossweight   as GrossWeight,
      total_weight  as TotalWeight,
      remark        as Remark,
      no_of_boxes   as No_of_boxes,
      @Semantics.systemDateTime.createdAt: true
      createdat     as Createdat,
      @Semantics.user.createdBy: true
      createdby     as Createdby,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat as Lastchangedat,
      _childs
}
