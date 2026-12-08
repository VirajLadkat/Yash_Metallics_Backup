@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Approver CBO''s CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zi_approver_cbo as select from zdt_approver

{
    key plant as Plant,
    key approvermailid as Approvermailid,
    approvername as Approvername,
    approverlevel as Approverlevel,
    approverleveldescription as Approverleveldescription,
    
    @Semantics.systemDateTime.createdAt: true
    createdat as Createdat,
    
    @Semantics.user.createdBy: true
    createdby as Createdby,
    
    @Semantics.user.localInstanceLastChangedBy: true
    lastchangedby as Lastchangedby,
    
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    lastchangedat as Lastchangedat,
    
    @Semantics.systemDateTime.localInstanceLastChangedAt: true
    locallastchangedat as Locallastchangedat

}
