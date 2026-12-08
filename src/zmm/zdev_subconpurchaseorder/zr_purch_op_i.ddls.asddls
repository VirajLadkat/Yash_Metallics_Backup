@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZPURCH_OP_I'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_PURCH_OP_I
  as select from zdt_purch_op_i
  
  association to parent ZR_PURCH_OP_H as _Head on _Head.UUID = $projection.UUID
  and _Head.Pono = $projection.Pono
{
  key uuid as UUID,
  key pono as Pono,
  key polineitem as Polineitem,
  key operationsrno as Operationsrno,
  key operation as Operation,
//  material as Material,
    @EndUserText.label: 'Material'
    material as Material,
  operationrate as Operationrate,
  castingvendor as Castingvendor,
  boringweight as Boringweight,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  uom as UOM,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  _Head
}
