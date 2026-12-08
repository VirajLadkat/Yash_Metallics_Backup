@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Manufacturing Order Status'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_MFG_ORDER_STATUS
  as select from I_ManufacturingOrderStatus as status
{
  key status.ManufacturingOrder,
  key status.StatusCode,
      status.StatusObject,
      status.StatusProfile,
      status.IsUserStatus,
      status.StatusIsActive,
      status.StatusIsInactive,
      status.ManufacturingOrderCategory
}
