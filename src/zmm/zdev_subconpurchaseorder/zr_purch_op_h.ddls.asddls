@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZPURCH_OP_H'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_PURCH_OP_H
  as select from zdt_purch_op_h
  
  composition [0..*] of ZR_PURCH_OP_I as _POOperations
  
{
  key uuid as UUID,
  key pono as Pono,
  supplier as Supplier,
  po_date as PoDate,
  @Semantics.user.createdBy: true
  createdby as Createdby,
  @Semantics.systemDateTime.createdAt: true
  createdat as Createdat,
  @Semantics.user.lastChangedBy: true
  lastchangedby as Lastchangedby,
  @Semantics.systemDateTime.lastChangedAt: true
  lastchangedat as Lastchangedat,
  _POOperations
}
