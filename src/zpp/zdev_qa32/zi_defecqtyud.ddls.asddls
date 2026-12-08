@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Defect Quantity UD Screen Database Table''s Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_DEFECQTYUD
  as select from zdt_defecqtyud
{
  key srno               as Srno,
  key inspectionlot      as Inspectionlot,
      createdat          as Createdat,
      createdby          as Createdby,
      lastchangedby      as Lastchangedby,
      lastchangedat      as Lastchangedat,
      locallastchangedat as Locallastchangedat,
      defectqty          as Defectqty,
      unrestrictedqty    as Unrestrictedqty,
      scrapqty           as Scrapqty,
      reworkreturnqty    as Reworkreturnqty,
      inspectionlotqty   as Inspectionlotqty
}
