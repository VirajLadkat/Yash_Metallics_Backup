@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Register - Composition View'
@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true

define root view entity ZC_SalesRegisterItem
  as select from ZI_SalesRegisterItem as SalesItem
{
      // ---------------------------------------------------------------
      // NOTE: The following fields from your requested sequence are NOT
      // present in the source view ZI_SalesRegisterItem, so they could
      // not be placed below. They must be added to the underlying CDS
      // interface view (association/field) first:
      //   9.  Gate Outward No.    -> already mapped via gateoutno
      //   10. Gate Outward Date   -> already mapped via gateoutdate
      //   37. Asn No.
      //   38. Grn No.
      //   39. Grn Date
      //   40. GRR Qty
      //   41. LR No.
      //   42. LR Date
      // ---------------------------------------------------------------
  key SalesItem.BillingDocument, // also serves as "Inv No." (item 5)
  
     @EndUserText.label: 'Invoice Item Number'
     @UI.lineItem: [{ position: 170, label: 'Invoice Item Number' }]
     @UI.identification: [{ position: 170, label: 'Invoice Item Number' }]
     key SalesItem.BillingDocumentItem,

      @EndUserText.label: 'Invoice Date'
      @UI.selectionField: [{ position: 1 }]
      SalesItem.Creationdate,
      
      @EndUserText.label: 'Customer'
      @UI.selectionField: [{ position: 2 }]
      @UI.hidden: true
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_Customer_VH', element: 'Customer' } }]
      SalesItem.Customer,
      
      @EndUserText.label: 'Material'
      @UI.selectionField: [{ position: 3 }]
      @UI.hidden: true
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_Material_VH', element: 'Material' } }]
      SalesItem.Material,
      
      @UI.selectionField: [{ position: 4 }]
      @EndUserText.label: 'Plant Code'
      @Consumption.valueHelpDefinition: [{ entity: { name: 'ZI_Plant_VH', element: 'Plant' } }]
      SalesItem.PlantCode,
      
      @UI.selectionField: [{ position: 5 }]
      @EndUserText.label: 'Distribution Channel'
      @UI.lineItem    : [{ position: 211, label: 'Distribution Channel' }]
      @UI.identification          : [{ position: 211, label: 'Distribution Channel' }]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_DistributionchnlSelection' , element: 'value_low' } } ]
      @Consumption.filter: { multipleSelections: true }
      SalesItem.Distribution_channel,

      @UI.selectionField: [{ position: 6 }]
      @EndUserText.label: 'Division'
      @Consumption.valueHelpDefinition: [ { entity: { name: 'I_Division', element: 'Division' } } ]
      SalesItem.Division,
      
      @EndUserText.label: 'Document Type'
      @UI.selectionField: [{ position: 7 }]
      @UI.lineItem    : [{ position: 210, label: 'Document Type' }]
      @UI.identification          : [{ position: 210, label: 'Document Type' }]
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_DocumentTypeSelection' , element: 'value_low' } } ]
      SalesItem.DocumentType,

      @EndUserText.label: 'Sales Order No.'
      SalesItem.SalesOrderNumber,

      @EndUserText.label: 'Delivery No.'
      SalesItem.DeliveryNumber,

      @EndUserText.label: 'Generation Date'
      SalesItem.GenerationDate,

      @EndUserText.label: 'Gate Outward No.'
      SalesItem.gateoutno,

      @EndUserText.label: 'Gate Outward Date'
      SalesItem.gateoutdate,

      @EndUserText.label: 'Customer Name'
      SalesItem.Customer_name,

      @EndUserText.label: 'Group Name'
      SalesItem.CustomerGroupCode,

      @EndUserText.label: 'Vendor Code'
      SalesItem.VendorCode,

      @EndUserText.label: 'Customer Po. No.'
      SalesItem.CustomerPONumber,

      @EndUserText.label: 'GSTIN'
      SalesItem.GSTIN,


      @EndUserText.label: 'Description'
      SalesItem.ItemDescription,

      @EndUserText.label: 'Part No.'
      SalesItem.PartNumber,

      @EndUserText.label: 'Weight'
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      SalesItem.Weight,

      @EndUserText.label: 'Quantity'
      @Semantics.quantity.unitOfMeasure: 'BillingQuantityUnit'
      @Aggregation.default: #SUM
      SalesItem.Quantity,

      @EndUserText.label: 'Total Wt.'
      @Semantics.quantity.unitOfMeasure: 'WeightUnit'
      SalesItem.TotalWeight,

      @EndUserText.label: 'Rate'
      SalesItem.BasicRate,

      @EndUserText.label: 'Unit'
      SalesItem.Unit,
      
      @EndUserText.label: 'Rounding'
      SalesItem.Roundingamount,

      @EndUserText.label: 'Basic Amount'
      SalesItem.BasicAmount,

      @EndUserText.label: 'Asse. Amount'
      SalesItem.AssessedAmount,

      @EndUserText.label: 'Tax Rate'
      SalesItem.Taxrate,

      @EndUserText.label: 'CGST'
      SalesItem.CGSTAmount,

      @EndUserText.label: 'SGST'
      SalesItem.SGSTAmount,

      @EndUserText.label: 'IGST'
      SalesItem.IGSTAmount,
      
      @EndUserText.label: 'TCS'
      SalesItem.TCSamount,
      
       @EndUserText.label: 'TCS Rate'
      SalesItem.TCSrate,

      @EndUserText.label: 'Total Tax Value'
      SalesItem.TotalTaxAmount,

      @EndUserText.label: 'Total'
      SalesItem.TotalAmount,

      @EndUserText.label: 'Sales Account'
      SalesItem.salesAccount,

      @EndUserText.label: 'Vehicle No.'
      SalesItem.vehicleno,

      @EndUserText.label: 'Transporter Name'
      SalesItem.Transportname,


      @EndUserText.label: 'Chapter No / HSN No'
        @UI.lineItem: [{ position: 400, label: 'Chapter No / HSN No' }]
        SalesItem.ChapterHSNNumber,
        
        @EndUserText.label: 'ASN No'
        @UI.lineItem: [{ position: 410, label: 'ASN No' }]
        SalesItem.Asn_no,
        
        @EndUserText.label: 'Grn No.'
        @UI.lineItem: [{ position: 420, label: 'Grn No.' }]
        SalesItem.Grn_no,
        
        @EndUserText.label: 'Grn Date'
        @UI.lineItem: [{ position: 430, label: 'Grn Date' }]
        SalesItem.Grn_date,
        
        @EndUserText.label: 'GRR Qty'
        @UI.lineItem: [{ position: 440, label: 'GRR Qty' }]
        SalesItem.Grn_Qty,
        
        @EndUserText.label: 'LR No.'
        @UI.lineItem: [{ position: 450, label: 'LR No.' }]
        SalesItem.Lr_no,
        
        @EndUserText.label: 'LR Date'
        @UI.lineItem: [{ position: 460, label: 'LR Date' }]
        SalesItem.Lr_date,
      // 37-42: Asn No., Grn No., Grn Date, GRR Qty, LR No., LR Date
      // -> not available in source view yet

      @EndUserText.label: 'Bill Pass No.'
      SalesItem.billpasno,

      @EndUserText.label: 'Bill Pass Date'
      SalesItem.billpasdate,

      @EndUserText.label: 'Currency'
      SalesItem.Currency,

      @EndUserText.label: 'Currency Rate'
      SalesItem.CurrencyRate,

      @EndUserText.label: 'FC Rate'
      SalesItem.FCRate,

      @EndUserText.label: 'FC Amount'
      SalesItem.FCAmount,

      @EndUserText.label: 'Port Name'
      SalesItem.portname,

      @EndUserText.label: 'Remark'
      SalesItem.Remark,

      // ---------------------------------------------------------------
      // Technical fields required only as unit-of-measure references
      // for the @Semantics.quantity annotations above. Not part of your
      // requested sequence — kept hidden so the UI/list order is clean.
      // ---------------------------------------------------------------

      @UI.hidden: true
      SalesItem.WeightUnit,

      @UI.hidden: true
      SalesItem.WeightUnitCalc,

      @UI.hidden: true
      SalesItem.BillingQuantityUnit,

      @UI.hidden: true
      SalesItem.TotalWeightUnit
}
//where (SalesItem.DocumentType = 'F2' and SalesItem.InvoiceCancelledStatus != 'X' and SalesItem.SaleOrderDocType = 'OR' ) or SalesItem.DocumentType = 'S1' 
//where (SalesItem.DocumentType = 'F2' or SalesItem.InvoiceCancelledStatus = 'X' and SalesItem.SaleOrderDocType = 'OR' ) or SalesItem.DocumentType = 'S1'


