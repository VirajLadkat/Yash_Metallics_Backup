@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTAPPROVAL'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_DTAPPROVAL
  provider contract transactional_query
  as projection on ZR_DTAPPROVAL
  association [1..1] to ZR_DTAPPROVAL as _BaseEntity on $projection.Inspectionlot = _BaseEntity.Inspectionlot and $projection.Plant = _BaseEntity.Plant and $projection.Approvermailid = _BaseEntity.Approvermailid
{
  key Inspectionlot,
  key Plant,
  key Approvermailid,
  Approvername,
  Approverlevel,
  Approverleveldescription,
  Status,
  RejectionReason,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  Createdat,
  @Semantics: {
    user.createdBy: true
  }
  Createdby,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  Lastchangedby,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Lastchangedat,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  Locallastchangedat,
  _BaseEntity
}
