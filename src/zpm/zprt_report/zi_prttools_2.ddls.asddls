@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'PRT Tools 2 Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PRTTools_2
  as select from    ZI_PRTTools       as prttools

    left outer join I_TechnicalObject as techobj   on techobj.Equipment = prttools.Equipment

    left outer join I_Equipment       as equipment on equipment.Equipment = prttools.Equipment

{
  key prttools.MeasurementDocument,
      prttools.MeasurementDocumentText,
      prttools.MeasuringPoint,
      prttools.MsmtRdngDate,
      prttools.CreationDate,
      prttools.MsmtDocumentReferredOrder,
      prttools.MeasurementReading,
      prttools.MeasurementCounterReading,
      prttools.MsmtCounterReadingDifference,
      prttools.Equipment,
      prttools.MeasurementReadingEntryUoM,

      techobj.MaintenancePlannerGroup,
      techobj.TechnicalObjectDescription,
      techobj.WorkCenterInternalID,
      techobj.TechObjStatusIsInactive,
      techobj._Equipment.MaintenancePlan,
      techobj.MaintenancePlanningPlant,

      equipment.EquipmentCategory
}
where
  equipment.EquipmentCategory = 'P'
