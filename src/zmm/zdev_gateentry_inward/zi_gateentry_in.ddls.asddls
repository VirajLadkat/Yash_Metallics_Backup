@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Enrty Inward Header Data'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_GATEENTRY_IN
  as select from zdt_gateentry_in
  composition [0..*] of ZI_GTENTRY_ITEM as _Item
  composition [0..*] of ZI_GTNTRY_CMPNT as _Component
{
  key gateentrynumber          as Gateentrynumber,
  key purchaseorder            as Purchaseorder,
      dcnumber                 as Dcnumber,
      plant                    as Plant,
      suppliername             as Suppliername,
      gatenumber               as Gatenumber,
      shift                    as Shift,
      gateentrydate            as Gateentrydate,
      gateentrytime            as Gateentrytime,
      gateperson               as Gateperson,
      challandate              as Challandate,
      pucvalidity              as Pucvalidity,
      drivername               as Drivername,
      transportername          as Transportername,
      supplierinvoicenumber    as Supplierinvoicenumber,
      deliverynote             as DeliveryNote,
      supplierinvoicedate      as Supplierinvoicedate,
      transporterinvoicenumber as Transporterinvoicenumber,
      insurancevalidity        as Insurancevalidity,
      drivermobilenumber       as Drivermobilenumber,
      vehicletype              as Vehicletype,
      ewaybillnumber           as Ewaybillnumber,
      ewaybilldate             as Ewaybilldate,
      einvoicenumber           as Einvoicenumber,
      einvoicedate             as Einvoicedate,
      modeoftransport          as Modeoftransport,
      fromdestination          as Fromdestination,
      vehiclenumber            as Vehiclenumber,
      createdby                as Createdby,
      createdat                as Createdat,
      lastchangedby            as Lastchangedby,
      lastchangedat            as Lastchangedat,
      locallastchangedat       as Locallastchangedat,
      _Item,
      _Component
}
