@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Outbound Delivery Item Base Layer'
define view entity ZI_OUTBDELIVERYITEM_BASE
  as select from    I_OutboundDelivery      as obd

    left outer join I_OutboundDeliveryItem  as obdi     on obdi.OutboundDelivery = obd.OutboundDelivery

    left outer join I_DeliveryDocumentItem  as delv     on  delv.DeliveryDocument     = obd.OutboundDelivery
                                                        and delv.DeliveryDocumentItem = obdi.OutboundDeliveryItem

    left outer join I_Product               as prd      on prd.Product = obdi.Product

    left outer join I_ProductDescription_2  as pdesc    on  pdesc.Product  = obdi.Product
                                                        and pdesc.Language = $session.system_language

    left outer join I_ProductPlantBasic     as prdpl    on  prdpl.Product = obdi.Product
                                                        and prdpl.Plant   = obdi.Plant

    left outer join I_Plant                 as PLANT    on PLANT.Plant = obdi.Plant

    left outer join I_ValuationArea         as vArea    on vArea.ValuationArea = PLANT.ValuationArea

    left outer join I_ProductValuationBasic as LOprdval on  LOprdval.Product       = prd.YY1_Valuatedmaterial_PRD
                                                        and LOprdval.ValuationArea = '1001'

    left outer join I_ProductValuationBasic as NLprdval on  NLprdval.Product       = obdi.Product
                                                        and NLprdval.ValuationArea = obdi.Plant
{
  key obd.OutboundDelivery,
  key obdi.OutboundDeliveryItem,
      delv.DeliveryDocument,
      delv.DeliveryDocumentItem,
      obd.DeliveryDocumentType,
      obdi.Product,
      prd.YY1_Valuatedmaterial_PRD,
      pdesc.ProductDescription,
      obdi.Plant,
      PLANT.AddressID,
      vArea.ValuationArea,
      vArea.CompanyCode,
      obdi.DeliveryQuantityUnit,
      @Semantics.quantity.unitOfMeasure: 'DeliveryQuantityUnit'
      obdi.ActualDeliveryQuantity,
      prdpl.ConsumptionTaxCtrlCode,

      // Valuation fields
      case
        when obd.DeliveryDocumentType = 'LO' then LOprdval.Currency
        else NLprdval.Currency
      end                              as Currency,

      case
        when obd.DeliveryDocumentType = 'LO' then LOprdval.InventoryValuationProcedure
        else NLprdval.InventoryValuationProcedure
      end                              as InventoryValuationProcedure,

      @Semantics.amount.currencyCode: 'Currency'
      case
        when obd.DeliveryDocumentType = 'LO' then LOprdval.StandardPrice
        else NLprdval.StandardPrice
      end                              as StandardPrice,

      @Semantics.amount.currencyCode: 'Currency'
      case
        when obd.DeliveryDocumentType = 'LO' then LOprdval.MovingAveragePrice
        else NLprdval.MovingAveragePrice
      end                              as MovingAveragePrice,

      @Semantics.amount.currencyCode: 'YY1_RatePcs_DLIC'
      delv.YY1_RatePcs_DLI,
      delv.YY1_RatePcs_DLIC,
      delv.YY1_Tax_DLI,

      // Base Price (pure decimal, no CUKY annotation)
      case
        when obd.DeliveryDocumentType = 'LO'
        then
          case
            when delv.YY1_RatePcs_DLI is not initial
              then cast( delv.YY1_RatePcs_DLI as abap.dec(15,2) )
            else
              case
                when LOprdval.InventoryValuationProcedure = 'S'
                  then cast( LOprdval.StandardPrice as abap.dec(11,2) )
                when LOprdval.InventoryValuationProcedure = 'V'
                  then cast( LOprdval.MovingAveragePrice as abap.dec(11,2) )
                else 0
              end
          end
        else
          case
            when delv.YY1_RatePcs_DLI is not initial
              then cast( delv.YY1_RatePcs_DLI as abap.dec(15,2) )
            else
              case
                when NLprdval.InventoryValuationProcedure = 'S'
                  then cast( NLprdval.StandardPrice as abap.dec(11,2) )
                when NLprdval.InventoryValuationProcedure = 'V'
                  then cast( NLprdval.MovingAveragePrice as abap.dec(11,2) )
                else 0
              end
          end
      end                              as Price,

      // NetItemPrice (calculated once, pure decimal)
      cast(
        case
          when obd.DeliveryDocumentType = 'LO'
          then
            case
              when delv.YY1_RatePcs_DLI is not initial
                then cast( delv.YY1_RatePcs_DLI as abap.dec(15,2) ) *
                     cast( obdi.ActualDeliveryQuantity as abap.dec(13,3) )
              else
                case
                  when LOprdval.InventoryValuationProcedure = 'S'
                    then cast( LOprdval.StandardPrice as abap.dec(11,2) ) *
                         cast( obdi.ActualDeliveryQuantity as abap.dec(13,3) )
                  when LOprdval.InventoryValuationProcedure = 'V'
                    then cast( LOprdval.MovingAveragePrice as abap.dec(11,2) ) *
                         cast( obdi.ActualDeliveryQuantity as abap.dec(13,3) )
                  else 0
                end
            end
          else
            case
              when delv.YY1_RatePcs_DLI is not initial
                then cast( delv.YY1_RatePcs_DLI as abap.dec(15,2) ) *
                     cast( obdi.ActualDeliveryQuantity as abap.dec(13,3) )
              else
                case
                  when NLprdval.InventoryValuationProcedure = 'S'
                    then cast( NLprdval.StandardPrice as abap.dec(11,2) ) *
                         cast( obdi.ActualDeliveryQuantity as abap.dec(13,3) )
                  when NLprdval.InventoryValuationProcedure = 'V'
                    then cast( NLprdval.MovingAveragePrice as abap.dec(11,2) ) *
                         cast( obdi.ActualDeliveryQuantity as abap.dec(13,3) )
                  else 0
                end
            end
        end as abap.dec(15, 2)
      )                                as NetItemPrice,

      // Rates (pure decimals)
      case
        when delv.YY1_Tax_DLI is not null and delv.YY1_Tax_DLI <> 0
          then cast( delv.YY1_Tax_DLI as abap.dec( 4,2 ) )
        else cast( 18.00 as abap.dec( 4, 2 ) )
      end                              as TaxRate,

      case
        when delv.YY1_Tax_DLI is not null and delv.YY1_Tax_DLI <> 0
          then division( delv.YY1_Tax_DLI, 2, 2 )
        else cast( 9.00 as abap.dec( 4, 2 ) )
      end                              as CGSTRate,

      case
        when delv.YY1_Tax_DLI is not null and delv.YY1_Tax_DLI <> 0
          then division( delv.YY1_Tax_DLI, 2, 2 )
        else cast( 9.00 as abap.dec( 4, 2 ) )
      end                              as SGSTRate,

      cast( 0.00 as abap.dec( 4, 2 ) ) as IGSTRate
}
where
  (
       obd.DeliveryDocumentType = 'NL'
    or obd.DeliveryDocumentType = 'LO'
  )
