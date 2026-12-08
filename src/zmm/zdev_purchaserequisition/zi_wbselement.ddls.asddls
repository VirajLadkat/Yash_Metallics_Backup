@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for WBS Element'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_WBSElement
  as select from I_EnterpriseProjectElement as a
  
{
  key ProjectElement          as WBSElement,
      ProjectElementUUID,
      ProjectElementDescription as WBSDescription,
      WBSElementInternalID
}
