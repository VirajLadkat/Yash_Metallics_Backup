@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTINT_SAV_CBO'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_INT_SAV_CBO
  as select from zdt_int_sav_cbo
{
  key uuid                  as UUID,
      transport_doc_no      as TransportDocNo,
      doc_indicator         as DocIndicator,
      document_no           as DocumentNo,
      document_year         as DocumentYear,
      document_item         as DocumentItem,
      material              as Material,
      @Semantics.quantity.unitOfMeasure: 'QuantityUnit'
      quantity              as Quantity,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_UnitOfMeasureStdVH',
        entity.element: 'UnitOfMeasure',
        useForValidation: true
      } ]
      quantity_unit         as QuantityUnit,
      route_uuid            as RouteUUID,
      route_from            as RouteFrom,
      vehicleno             as VehicleNo,
      supplier              as Supplier,
      route_to              as RouteTo,
      kms                   as Kms,
      @Semantics.amount.currencyCode: 'Currency'
      price                 as Price,
      @Consumption.valueHelpDefinition: [ {
        entity.name: 'I_CurrencyStdVH',
        entity.element: 'Currency',
        useForValidation: true
      } ]
      currency              as Currency,
      price_basis           as PriceBasis,
      @Semantics.amount.currencyCode: 'Currency'
      total_amount          as TotalAmount,
      created_on            as CreatedOn,
      @Semantics.user.createdBy: true
      created_by            as CreatedBy,
      @Semantics.systemDateTime.createdAt: true
      created_at            as CreatedAt,
      @Semantics.user.localInstanceLastChangedBy: true
      last_changed_by       as LastChangedBy,
      @Semantics.systemDateTime.lastChangedAt: true
      last_changed_at       as LastChangedAt,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_last_changed_at as LocalLastChangedAt
}
