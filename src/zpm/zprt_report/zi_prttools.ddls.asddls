@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PRT Tools Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PRTTools
  as select from    I_MeasurementDocument as mdoc

    left outer join I_ManufacturingOrder  as manufactureorder on manufactureorder.ObjectInternalID = mdoc.MeasurementDocument

{
  key mdoc.MeasurementDocument,
      mdoc.MeasurementDocumentText,
      mdoc.MeasuringPoint,
      mdoc.MsmtRdngDate,
      mdoc.CreationDate,
      mdoc.MsmtDocumentReferredOrder,
      mdoc.MeasurementReading,
      mdoc.MeasurementCounterReading,
      mdoc.MsmtCounterReadingDifference,
      mdoc._MeasuringPoint._Equipment.Equipment,
      mdoc.MeasurementReadingEntryUoM,
      mdoc.SingleLevelDeletionLogicFlag,
      mdoc.MsmtRdngIsReversed,
      mdoc.MsmtCounterReadingIsReplaced,
      mdoc.MeasurementDocumentCatalogType,
      mdoc.MeasurementDocumentCodeGroup,

      manufactureorder.ProductionPlant,
      manufactureorder.PlanningPlant
}

where
  mdoc.MsmtRdngIsReversed = ''
