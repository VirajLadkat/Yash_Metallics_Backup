@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Plan Item data definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_SALESPLANI
  as select from zdt_salesplani
  association to parent ZI_SALESPLANH as _Head on _Head.Uuid = $projection.Uuid
{
  key uuid          as Uuid,
  key uuid_child    as Uuid_Child,
      srno          as Srno,
      material      as Material,
      materialname  as Materialname,
      scheduleqty   as Scheduleqty,
      planqty       as Planqty,
      @Semantics.systemDateTime.createdAt: true
      createdat     as Createdat,
      @Semantics.user.createdBy: true
      createdby     as Createdby,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat as Lastchangedat,
      _Head
}
