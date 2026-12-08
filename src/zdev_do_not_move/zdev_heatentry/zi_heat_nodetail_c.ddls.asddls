@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Heat NO Details Child'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZI_HEAT_NODETAIL_C
  as select from zheat_nodetail_c as Child

  association to parent ZI_HEAT_NO_DETAILS as _Parent
    on  $projection.ID = _Parent.ID and $projection.UUID = _Parent.UUID
{
       @UI.hidden: true
       key uuid as UUID,
       key id              as     ID,
       Child.serialno1           as SerialNo1,
          
       Child.chargemixcomponent1 as ChargemixComponent1,

          Child.cmixcompdesc1       as CmixCompDesc1,

          Child.componentqty1       as ComponentQty1,

          Child.componentunit1      as ComponentUnit1,

          _Parent
}
