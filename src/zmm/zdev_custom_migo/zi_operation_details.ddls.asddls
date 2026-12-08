@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Operation Details for MIGO'
define view entity ZI_OPERATION_DETAILS
  as select from I_MfgBOOMaterialAssignment as BOM
  association [0..*] to I_MfgBOOOperationChangeState as _Operation on  _Operation.BillOfOperationsGroup   = BOM.BillOfOperationsGroup
                                                                   and _Operation.BillOfOperationsVariant = BOM.BillOfOperationsVariant
                                                                   and _Operation.BillOfOperationsType    = BOM.BillOfOperationsType
{
  key BOM.Product,
  key BOM.Plant,
  key BOM.BillOfOperationsType,
  key BOM.BillOfOperationsGroup,
  key BOM.BillOfOperationsVariant,
  key BOM.BOOToMaterialInternalID,
  key _Operation.BOOOpInternalVersionCounter,
      _Operation.Operation_2,
      _Operation.OperationText

}
