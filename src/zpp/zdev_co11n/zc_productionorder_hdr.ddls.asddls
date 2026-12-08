@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View for Production Order Header'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true

define root view entity ZC_PRODUCTIONORDER_HDR
  as select from ZI_PRODUCTIONORDER_HDR
{
      @EndUserText: { 
       label: 'Manufacturing Order',
       quickInfo: 'Manufacturing Order ID'
        }
      key ManufacturingOrder,

    
      @EndUserText: { 
      label: 'Operation Internal ID', 
      quickInfo: 'Internal Identifier of an Operation' 
      }
      key OrderOperationInternalID,
      
       @EndUserText: { 
      label: 'Order Type', 
      quickInfo: 'Manufacturing Order Type' 
      }
      ManufacturingOrderType,

      @EndUserText: { 
      label: 'Operation or Phase', 
      quickInfo: 'Operation or Phase Number' 
      }
      ManufacturingOrderOperation_2,

      @EndUserText: { 
      label: 'Plant', 
      quickInfo: 'Production Plant' 
      }
      Plant,

      @EndUserText: { 
      label: 'Operation Text', 
      quickInfo: 'Manufacturing Order Operation Text' 
      }
      MfgOrderOperationText,

      @EndUserText: { 
      label: 'Order Internal ID', 
      quickInfo: 'Order Internal Bill Of Operations' 
      }
      OrderInternalBillOfOperations,

      @EndUserText: { 
      label: 'Mfg Order Operation', 
      quickInfo: 'Manufacturing Order Operation' 
      }
      ManufacturingOrderOperation,

      @EndUserText: { 
      label: 'Work Center', quickInfo: 
      'Work Center Internal ID' 
      }
      WorkCenter,

      // --- Unit Fields ---
      @EndUserText: { 
      label: 'Std. Work Qty Unit 1', 
      quickInfo: 'Work Center Standard Work Quantity Unit 1' 
      }
      WorkCenterStandardWorkQtyUnit1,

      @EndUserText: { 
      label: 'Std. Work Qty Unit 2', 
      quickInfo: 'Work Center Standard Work Quantity Unit 2' 
      }
      WorkCenterStandardWorkQtyUnit2,

      @EndUserText: { 
      label: 'Std. Work Qty Unit 3', 
      quickInfo: 'Work Center Standard Work Quantity Unit 3' 
      }
      WorkCenterStandardWorkQtyUnit3,

      @EndUserText: { 
      label: 'Std. Work Qty Unit 4', 
      quickInfo: 'Work Center Standard Work Quantity Unit 4' 
      }
      WorkCenterStandardWorkQtyUnit4,

      @EndUserText: { 
      label: 'Std. Work Qty Unit 5', 
      quickInfo: 'Work Center Standard Work Quantity Unit 5' 
      }
      WorkCenterStandardWorkQtyUnit5,

      @EndUserText: { 
      label: 'Std. Work Qty Unit 6', 
      quickInfo: 'Work Center Standard Work Quantity Unit 6' 
      }
      WorkCenterStandardWorkQtyUnit6,

      // --- Quantity Fields mapped to Units ---
      @EndUserText: { 
      label: 'Std. Work Qty 1', 
      quickInfo: 'Work Center Standard Work Quantity 1' 
      }
      @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit1'
      WorkCenterStandardWorkQty1,

      @EndUserText: { 
      label: 'Std. Work Qty 2', 
      quickInfo: 'Work Center Standard Work Quantity 2' 
      }
      @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit2'
      WorkCenterStandardWorkQty2,

      @EndUserText: { 
      label: 'Std. Work Qty 3', 
      quickInfo: 'Work Center Standard Work Quantity 3' 
      }
      @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit3'
      WorkCenterStandardWorkQty3,

      @EndUserText: { 
      label: 'Std. Work Qty 4', 
      quickInfo: 'Work Center Standard Work Quantity 4' 
      }
      @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit4'
      WorkCenterStandardWorkQty4,

      @EndUserText: { 
      label: 'Std. Work Qty 5', 
      quickInfo: 'Work Center Standard Work Quantity 5' 
      }
      @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit5'
      WorkCenterStandardWorkQty5,

      @EndUserText: { 
      label: 'Std. Work Qty 6', 
      quickInfo: 'Work Center Standard Work Quantity 6' 
      }
      @Semantics.quantity.unitOfMeasure: 'WorkCenterStandardWorkQtyUnit6'
      WorkCenterStandardWorkQty6
}
