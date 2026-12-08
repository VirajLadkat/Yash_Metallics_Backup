@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_SALESPLAN_REPORT Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_SALESPLAN_REPORT
  as select from    ZI_SALESPLANH                  as spheader
    left outer join ZI_SALESPLANI                  as spitem       on spitem.Uuid = spheader.Uuid
    left outer join I_OutboundDelivery             as outbound     on outbound.SoldToParty = cast(
      lpad(
        spheader.Customer, 10, '0'
      )                                            as kunnr
    )
    left outer join I_Product                      as prd          on prd.Product = spitem.Material
    left outer join I_OutboundDeliveryItem         as outbounditem on outbounditem.OutboundDelivery = outbound.OutboundDelivery
    left outer join I_SalesOrderItem               as so           on  so.SoldToParty       = cast(
      lpad(
        spheader.Customer, 10, '0'
      )                                            as kunnr
    )
                                                                   and so.Product           = spitem.Material
                                                                   and (
                                                                      so.SDProcessStatus    = 'A'
                                                                      or so.SDProcessStatus = 'B'
                                                                    )
    left outer join I_SalesOrderItemPricingElement as salesprice   on salesprice.SalesOrder = so.SalesOrder



{
  key                  spheader.Uuid                       as Uuid,
  key                  spheader.Scheduleno                 as Scheduleno,
                       spheader.Schedulemonth              as Schedulemonth,
                       outbounditem.CreationDate           as CreationDate,
                       outbound.SoldToParty,
                       spheader.Customer                   as Customer,
                       spheader.Customername               as Customername,
                       outbound.CustomerGroup              as ShortName,
                       spitem.Material                     as Material,
                       spitem.Materialname                 as MaterialName,
                       prd.YY1_MaterialCategory_PRD        as MaterialCategory,

                       outbounditem.Plant,
                       prd.WeightUnit,
                       @Semantics.quantity.unitOfMeasure: 'WeightUnit'
                       prd.NetWeight                       as CastingWeight,

                       salesprice.TransactionCurrency,
                       @Semantics.amount.currencyCode: 'TransactionCurrency'
                       salesprice.ConditionRateAmount      as ValuePC,
                       //spheader.TotalScheduleQty                                                                        as ScheduleQuantity,
                       spitem.Scheduleqty                  as ScheduleQuantity,
                       spitem.Planqty,
                       outbounditem.DeliveryQuantityUnit,
                       @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
                       outbounditem.ActualDeliveryQuantity as SalesQuantity,
                       outbounditem.OutboundDelivery,
                       salesprice.ConditionType,
    
                       outbounditem.ReferenceSDDocument,
                       salesprice.SalesOrder,
                       so.SalesOrder                       as so



                       //                       cast((cast( spheader.TotalScheduleQty as abap.dec( 15, 2 ) )
                       //                        - cast( outbounditem.ActualDeliveryQuantity as abap.dec( 15, 2 ) )) as abap.dec( 15, 2 ) )      as BacklogInQyantity,
                       //
                       //                       cast((cast( spheader.TotalScheduleQty as abap.dec( 15, 2 ) )
                       //                       * cast(  salesprice.ConditionAmount  as abap.dec( 15, 2 ) )) as abap.dec( 15, 2 ) )              as ScheduleValue,
                       //
                       //                       cast((cast(salesprice.ConditionAmount  as abap.dec( 15, 2 ) )
                       //                       * cast( outbounditem.ActualDeliveryQuantity as abap.dec( 15, 2 ) )) as abap.dec( 15, 2 ) )       as SalesValue,
                       //
                       //                       cast(( cast( spheader.TotalScheduleQty as abap.dec( 15, 2 ) )
                       //                            - cast( outbounditem.ActualDeliveryQuantity as abap.dec( 15, 2 ) ) )
                       //                            * cast( salesprice.ConditionAmount as abap.dec( 15, 2 ) )
                       //                            as abap.dec( 15, 2 ) )                                                                      as BacklogInValue,
                       //
                       //                       cast(( cast( outbounditem.ItemNetWeight as abap.dec( 15, 2 ) )
                       //                             * cast( spheader.TotalScheduleQty as abap.dec( 15, 2 ) ) ) as abap.dec( 15, 2 ) )          as ScheduleTonnage,
                       //
                       //                       cast(( cast( outbounditem.ItemNetWeight as abap.dec( 15, 2 ) )
                       //                            * cast( outbounditem.ActualDeliveryQuantity as abap.dec( 15, 2 ) ) ) as abap.dec( 15, 2 ) ) as SalesTonnage,
                       //
                       //                       cast(( cast( outbounditem.ItemNetWeight as abap.dec( 15, 2 ) )
                       //                            * cast( spheader.TotalScheduleQty as abap.dec( 15, 2 ) )
                       //                            - cast( outbounditem.ItemNetWeight as abap.dec( 15, 2 ) )
                       //                           * cast( outbounditem.ActualDeliveryQuantity as abap.dec( 15, 2 ) ) )
                       //                            as abap.dec( 15, 2 ) )                                                                      as BacklogInTonnage,
                       //
                       //                       cast(( cast( outbounditem.ActualDeliveryQuantity as abap.dec(15,2) )
                       //                       / case when spheader.TotalScheduleQty = 0 then 1 else cast(spheader.TotalScheduleQty as abap.dec(15,2)) end
                       //                       * 100 ) as abap.dec(15,2))                                                                       as Dispatchpercentage
                       //                       outbound.DeliveryDocumentType

}
where
      outbound.DeliveryDocumentType             =  'LF'
  and salesprice.ConditionType                  =  'PPR0'
  and substring( spheader.Schedulemonth, 1, 2 ) >= substring( cast( outbounditem.CreationDate as abap.char( 8 ) ), 5, 2 )
  and substring( spheader.Schedulemonth, 7, 4 ) >= substring( cast( outbounditem.CreationDate as abap.char( 8 ) ), 1, 4 )
