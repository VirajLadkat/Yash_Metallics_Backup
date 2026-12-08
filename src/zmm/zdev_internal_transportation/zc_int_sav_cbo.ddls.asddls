@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTINT_SAV_CBO'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity ZC_INT_SAV_CBO
  provider contract transactional_query
  as projection on ZR_INT_SAV_CBO
  association [1..1] to ZR_INT_SAV_CBO as _BaseEntity on $projection.UUID = _BaseEntity.UUID
{
  key UUID,
  TransportDocNo,
  DocIndicator,
  DocumentNo,
  DocumentYear,
  DocumentItem,
  Material,
  @Semantics: {
    quantity.unitOfMeasure: 'QuantityUnit'
  }
  Quantity,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'UnitOfMeasure', 
      entity.name: 'I_UnitOfMeasureStdVH', 
      useForValidation: true
    } ]
  }
  QuantityUnit,
  RouteUUID,
  RouteFrom,
  RouteTo,
  VehicleNo,
  Supplier,
  Kms,
  @Semantics: {
    amount.currencyCode: 'Currency'
  }
  Price,
  @Consumption: {
    valueHelpDefinition: [ {
      entity.element: 'Currency', 
      entity.name: 'I_CurrencyStdVH', 
      useForValidation: true
    } ]
  }
  Currency,
  PriceBasis,
  @Semantics: {
    amount.currencyCode: 'Currency'
  }
  TotalAmount,
  CreatedOn,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.localInstanceLastChangedBy: true
  }
  LastChangedBy,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
