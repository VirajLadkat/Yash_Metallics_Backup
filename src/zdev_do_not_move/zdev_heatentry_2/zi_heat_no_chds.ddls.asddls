@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Heat NO Component Details Child CDS'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZI_HEAT_NO_CHDS
  as select from zdt_heat_no_chds as CHILD
  association to parent ZI_HEAT_NO_DTLS as _Parent1 on $projection.ParentUUID = _Parent1.UUID

{
  key uuid                      as UUID,
      parentuuid                as ParentUUID,
      CHILD.serialno1           as SerialNo1,

      CHILD.chargemixcomponent1 as ChargemixComponent1,

      CHILD.cmixcompdesc1       as CmixCompDesc1,

      CHILD.componentqty1       as ComponentQty1,

      CHILD.componentunit1      as ComponentUnit1,

      _Parent1 // Make association public
}
