@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Project Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PROJECT
  as select from I_EnterpriseProject as proj
{
  key proj.ProjectInternalID,
      proj.Project,
      proj.ProjectDescription,
      proj.CompanyCode,
      proj.Plant,
      proj.ProjectProfileCode,
      proj.EnterpriseProjectType
}
