@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BUDGET LINE REPORT CDS-1'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BudgetRep_EntProj
  as select from    I_EnterpriseProjectElement as entprojelement
    left outer join I_EnterpriseProject        as entproj   on entprojelement.ProjectUUID = entproj.ProjectUUID
  //    and entprojelement.ProjectInternalID = entproj.ProjectInternalID
  //                                                                 and entprojelement.WBSElementInternalID = entproj.WBSElementInternalID

    left outer join I_CompanyCodePeriod         as opaccount on  opaccount.CompanyCode  = entproj.CompanyCode
    
    left outer join I_CompanyCode as compcode on compcode.CompanyCode = entproj.CompanyCode

{
  key entprojelement.WBSElementInternalID,
  key entproj.ProjectInternalID,
      entprojelement.ProjectUUID,
      entproj.Plant,
      entproj.ProjectProfileCode,
      entproj.Project,
      entproj.EnterpriseProjectType,

      entprojelement.ProjectElement,
      entprojelement.ProjectElementDescription,
      entprojelement.ProcessingStatus,
      entprojelement.ProfitCenter,
      entprojelement.PlannedStartDate,
      entprojelement.PlannedEndDate,
      entprojelement.CompanyCode,
      
      compcode.CompanyCodeName,
      //      entprojelement.companycodedescription,

      opaccount.ProductCurrentFiscalYear
}

