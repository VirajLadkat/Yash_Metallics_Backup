@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project and wbs element Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PROJANDWBS
  as select from I_EnterpriseProject as proj
  association [0..*] to I_EnterpriseProjectElement as projwbs on projwbs.ProjectInternalID = proj.ProjectInternalID
{
  key projwbs.ProjectElement,
      projwbs.ProjectElementDescription,
      proj.Project,
      proj.ProjectInternalID,
      projwbs.WBSElementInternalID,
      proj.CompanyCode
}
