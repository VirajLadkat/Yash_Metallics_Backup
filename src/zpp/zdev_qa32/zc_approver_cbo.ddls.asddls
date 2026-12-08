@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'QA32 Approver CBO''s CDS Projection View'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zc_approver_cbo
  provider contract transactional_query
  as projection on zi_approver_cbo
{

  key Plant,
  key Approvermailid,
      Approvername,
      Approverlevel,
      Approverleveldescription,
      Createdat,
      Createdby,
      Lastchangedby,
      Lastchangedat,
      Locallastchangedat
}
