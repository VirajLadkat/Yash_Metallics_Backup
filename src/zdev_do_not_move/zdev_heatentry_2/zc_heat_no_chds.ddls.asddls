@EndUserText.label: 'Heat No Details - Projection Child'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define view entity ZC_HEAT_NO_CHDS
  as projection on ZI_HEAT_NO_CHDS
{
  key UUID,
      ParentUUID,
      SerialNo1,
      ChargemixComponent1,
      CmixCompDesc1,
      ComponentQty1,
      ComponentUnit1

//      _head : redirected to parent ZC_HEAT_NO_DTLS 
}
