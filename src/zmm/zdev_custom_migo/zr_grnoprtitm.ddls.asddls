@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZGRNOPRTITM'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define view entity ZR_GRNOPRTITM
  as select from zdt_grnoprtitm
  
    association to parent ZR_GRNOPRTNHDR as _Head on _Head.Plant = $projection.Plant
  and _Head.Supplier = $projection.Supplier
  and _Head.Purchaseorder = $projection.Purchaseorder
    and _Head.Postingdate = $projection.Postingdate
{
  key plant as Plant,
  key supplier as Supplier,
  key postingdate as Postingdate,
  key purchaseorder as Purchaseorder,
  key material as Material,
  key polineitem as Polineitem,
  key operation as Operation,
  boringweight as Boringweight,
  boringqty as Boringqty,
  @Consumption.valueHelpDefinition: [ {
    entity.name: 'I_UnitOfMeasureStdVH', 
    entity.element: 'UnitOfMeasure', 
    useForValidation: true
  } ]
  uom as UOM,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.user.localInstanceLastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.localInstanceLastChangedAt: true
  lastchangedat as Lastchangedat,
  _Head
}
