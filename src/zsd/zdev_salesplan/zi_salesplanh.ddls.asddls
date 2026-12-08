@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Plan Header data definition'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SALESPLANH
  as select from zdt_salesplanh
  composition [0..*] of ZI_SALESPLANI as _SalesItem
{
  key uuid              as Uuid,
      scheduleno        as Scheduleno,
      creationdate      as Creationdate,
      customer          as Customer,
      customername      as Customername,
      referenceno       as Referenceno,
      referencedate     as Referencedate,
      salestype         as Salestype,
      schedulemonth     as Schedulemonth,
      salesplanmonth    as SalesPlanMonth,
      totalscheduleqty as TotalScheduleQty,
      totalplannedqty   as TotalPlannedQty,
      remarks           as Remarks,
      @Semantics.systemDateTime.createdAt: true
      createdat         as Createdat,
      @Semantics.user.createdBy: true
      createdby         as Createdby,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby     as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat     as Lastchangedat,
      _SalesItem
}
