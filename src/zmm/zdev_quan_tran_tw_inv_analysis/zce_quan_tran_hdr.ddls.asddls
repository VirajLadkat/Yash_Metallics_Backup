@EndUserText.label: 'Quantitative Inventory Analysis'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_QUAN_TRAN_QUERY'
@UI.headerInfo: {
  typeName: 'Inventory Analysis',
  typeNamePlural: 'Inventory Analysis',
  title: { value: 'BillOfMaterialComponent' },
  description: { value: 'ParentMaterial' }
}
@UI.presentationVariant: [{
  visualizations: [{ type: #AS_LINEITEM }]
}]
@UI.lineItem: [{ criticality: 'RowHighlight' }]
define root custom entity ZCE_QUAN_TRAN_HDR
{
  @UI.selectionField: [{ position: 10 }]
  @Consumption.filter.mandatory: true
  @Consumption.filter.selectionType: #INTERVAL
  @UI.lineItem: [{ hidden: true }]
  key PostingDate : budat;

  @UI.hidden: true
  key ExplosionNode : abap.numc(6);

  @UI.selectionField: [{ position: 40 }]
  @UI.lineItem: [{ position: 10, label: 'Plant', importance: #HIGH }]
  @Consumption.filter.mandatory: true
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_PlantStdVH', element: 'Plant' } }]
  key Plant : werks_d;

  @UI.selectionField: [{ position: 20 }]
  @UI.lineItem: [{ hidden: true }]
  @Consumption.filter.mandatory: true
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_ProductStdVH', element: 'Product' } }]
  key Material : matnr;

  @UI.selectionField: [{ position: 30 }]
  @UI.lineItem: [{ position: 35, label: 'BOM Alternative', importance: #HIGH }]
  @Consumption.valueHelpDefinition: [{
    entity: { name: 'I_MaterialBOMLink', element: 'BillOfMaterialVariant' },
    additionalBinding: [
      { localElement: 'Plant',    element: 'Plant',    usage: #FILTER },
      { localElement: 'Material', element: 'Material', usage: #FILTER }
    ]
  }]
  key BillOfMaterialVariant : abap.char(2);

  @UI.lineItem: [{ position: 40, label: 'Material', importance: #HIGH, criticality: 'RowHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  key BillOfMaterialComponent : matnr;

  @UI.lineItem: [{ position: 42, label: 'Material Description', importance: #HIGH, criticality: 'RowHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  ProductDescription : abap.char(40);

  @UI.lineItem: [{ position: 44, label: 'Drawing No', importance: #HIGH, criticality: 'RowHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  DrawingNumber : abap.char(40);

  @UI.lineItem: [{ position: 46, label: 'Part No', importance: #HIGH, criticality: 'RowHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  PartNumber : abap.char(40);

  @UI.lineItem: [{ position: 30, label: 'Bill of Material', importance: #HIGH }]
  BillOfMaterial : abap.char(8);

  @UI.selectionField: [{ position: 25 }]
  @UI.lineItem: [{ hidden: true }]
  @Consumption.valueHelpDefinition: [{ entity: { name: 'I_ProductTypeVH', element: 'ProductType' } }]
  MaterialType : mtart;

  @UI.lineItem: [{ position: 20, label: 'Header Material', importance: #HIGH, criticality: 'RowHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  ParentMaterial : matnr;

  @UI.lineItem: [{ position: 50, label: 'Level', importance: #HIGH, criticality: 'RowHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  BOMLevel : abap.char(2);

  @UI.lineItem: [{ position: 60, label: 'Qty Per', importance: #HIGH }]
  BOMItemQty : abap.dec(13,3);

  @UI.hidden: true
  RowHighlight : abap.int1;

  @UI.hidden: true
  IncreaseHighlight : abap.int1;

  @UI.hidden: true
  DecreaseHighlight : abap.int1;

  @Semantics.currencyCode: true
  @UI.hidden: true
  CurrencyCode : waers;

  @UI.lineItem: [{ position: 75, label: 'Inhouse OP Stock', importance: #HIGH }]
  InhouseOpeningStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 76, label: 'Inhouse OP Stock Value', importance: #HIGH }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  InhouseOpeningStockValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 78, label: 'Vendor OP Stock', importance: #HIGH }]
  VendorOpeningStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 79, label: 'Vendor Prov. Stock Value', importance: #HIGH }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  VendorProvStockValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 80, label: 'OP Stock', importance: #HIGH }]
  OpeningStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 85, label: 'OP Stock Value', importance: #HIGH }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  OpeningStockValue : abap.curr(15,2);

  @UI.lineItem: [{ hidden: true }]
  OpeningStockTotal : abap.dec(13,3);

  @UI.lineItem: [{ position: 100, label: '951', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty951 : abap.dec(13,3);

  @UI.lineItem: [{ position: 110, label: '101', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty101 : abap.dec(13,3);

  @UI.lineItem: [{ position: 115, label: 'Purchase Value', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  PurchaseValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 118, label: '542', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty542 : abap.dec(13,3);

  @UI.lineItem: [{ position: 120, label: '657', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty657 : abap.dec(13,3);

  @UI.lineItem: [{ position: 130, label: '942', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty942 : abap.dec(13,3);

  @UI.lineItem: [{ position: 140, label: '945', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty945 : abap.dec(13,3);

  @UI.lineItem: [{ position: 142, label: '944', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty944 : abap.dec(13,3);

  @UI.lineItem: [{ position: 144, label: '912', importance: #HIGH, criticality: 'IncreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty912 : abap.dec(13,3);

  @UI.lineItem: [{ position: 150, label: '601 (LO)', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty601LO : abap.dec(13,3);

  @UI.lineItem: [{ position: 160, label: '161/122', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty161_122 : abap.dec(13,3);

  @UI.lineItem: [{ position: 165, label: 'Purchase Return Value', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  PurchaseReturnValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 168, label: '541', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty541 : abap.dec(13,3);

  @UI.lineItem: [{ position: 170, label: '601 (LF)', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty601LF : abap.dec(13,3);

  @UI.lineItem: [{ position: 180, label: '941', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty941 : abap.dec(13,3);

  @UI.lineItem: [{ position: 182, label: '943', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty943 : abap.dec(13,3);

  @UI.lineItem: [{ position: 184, label: '946', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty946 : abap.dec(13,3);

  @UI.lineItem: [{ position: 186, label: '911', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty911 : abap.dec(13,3);

  @UI.lineItem: [{ position: 188, label: '952', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  Qty952 : abap.dec(13,3);

  @UI.lineItem: [{ position: 200, label: 'Scrap Note', importance: #HIGH, criticality: 'DecreaseHighlight', criticalityRepresentation: #WITHOUT_ICON }]
  QtyScrap : abap.dec(13,3);

  @UI.lineItem: [{ position: 205, label: 'Inhouse CL Stock', importance: #HIGH }]
  InhouseClosingStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 206, label: 'Inhouse CL Stock Value', importance: #HIGH }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  InhouseClosingStockValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 208, label: 'Vendor CL Stock', importance: #HIGH }]
  VendorClosingStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 209, label: 'Vendor CL Stock Value', importance: #HIGH }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  VendorClosingStockValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 210, label: 'CL Stock', importance: #HIGH }]
  ClosingStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 215, label: 'CL Stock Value', importance: #HIGH }]
  @Semantics.amount.currencyCode: 'CurrencyCode'
  ClosingStockValue : abap.curr(15,2);

  @UI.lineItem: [{ position: 220, label: 'Expected Cl Stock', importance: #HIGH }]
  ExpectedClosingStock : abap.dec(13,3);

  @UI.lineItem: [{ position: 230, label: 'DIFF', importance: #HIGH }]
  DifferenceQty : abap.dec(13,3);
}
