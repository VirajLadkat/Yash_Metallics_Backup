@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTAPPROVAL'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_DTAPPROVAL
  as select from zdt_approval
{
  key inspectionlot            as Inspectionlot,
  key plant                    as Plant,
  key approvermailid           as Approvermailid,
      approvername             as Approvername,
      approverlevel            as Approverlevel,
      approverleveldescription as Approverleveldescription,
      status                   as Status,
      rejectionreason          as RejectionReason,
      @Semantics.systemDateTime.createdAt: true
      createdat                as Createdat,
      @Semantics.user.createdBy: true
      createdby                as Createdby,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby            as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat            as Lastchangedat,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchangedat       as Locallastchangedat
}
