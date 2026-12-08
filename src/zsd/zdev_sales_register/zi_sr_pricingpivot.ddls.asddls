@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Sales Register - Pricing Pivot'

define view entity ZI_SR_PricingPivot
  as select from I_BillingDocumentItemPrcgElmnt
  association [0..1] to I_BillingDocument     as _BillingDocument on  $projection.BillingDocument = _BillingDocument.BillingDocument
  association [0..1] to I_BillingDocumentItem as _BillingItem     on  $projection.BillingDocument     = _BillingItem.BillingDocument
                                                                  and $projection.BillingDocumentItem = _BillingItem.BillingDocumentItem
{
  key BillingDocument,
  key BillingDocumentItem,

      // Currency from header
      _BillingDocument.TransactionCurrency                                                                                                                       as Currency,

      // Distribution Channel for export logic
      _BillingDocument.DistributionChannel                                                                                                                       as DistributionChannel,

      // Exchange Rate from header
      _BillingDocument.AccountingExchangeRate                                                                                                                    as CurrencyRate,

      // Amount fields with currency reference
      // Basic Amount with exchange rate applied - cast CURR to DEC first
      @Semantics.amount.currencyCode: 'Currency'
      max(
        case
          when ConditionType = 'PPR0'
          then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1)
          else 0
        end
      )                                                                                                                                                          as BasicAmount,

      @Semantics.amount.currencyCode: 'Currency'
      max( case when ConditionType = 'ZPAC' then ConditionAmount end )                                                                                           as ZPACAmount,

      @Semantics.amount.currencyCode: 'Currency'
      max( case when ConditionType = 'ZFRT' then ConditionAmount end )                                                                                           as ZFRTAmount,

      @Semantics.amount.currencyCode: 'Currency'
      ( max( case when ConditionType = 'PPR0' then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1) else 0 end ) +
        max( case when ConditionType = 'ZPAC' then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1) else 0 end ) +
        max( case when ConditionType = 'ZFRT' then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1) else 0 end ) ) as AssessedAmount,

      max(
      case
      when ConditionType = 'JOCG'
      then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1)
      else 0
      end
      )                                                                                                                                                          as CGSTAmount,

      max(
        case
          when ConditionType = 'JOSG'
          then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1)
          else 0
        end
      )                                                                                                                                                          as SGSTAmount,

      max(
        case
          when ConditionType = 'JOIG'
          then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1)
          else 0
        end
      )

                                                                                                                                                                 as IGSTAmount,
      max(
        case
          when ConditionType = 'JTC2'
          then cast(ConditionAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1)
          else 0
        end
      )                                                                                                                                                          as TCSAmount,                                                                                                                                                           

      max(
        cast( _BillingItem.TaxAmount as abap.dec(15,2) ) * coalesce( _BillingDocument.AccountingExchangeRate, 1 )
      )                                                                                                                                                          as TotalTaxAmount,

      max(
          cast(CndnRoundingOffDiffAmount as abap.dec(15,2)) * coalesce(_BillingDocument.AccountingExchangeRate, 1)
        )                                                                                                                                                        as RoundingAmount,

      @Semantics.amount.currencyCode: 'Currency'
      ( max( case when ConditionType = 'PPR0' then ConditionAmount end ) +
        max( case when ConditionType = 'ZPAC' then ConditionAmount end ) +
        max( case when ConditionType = 'ZFRT' then ConditionAmount end ) +
        max( case when ConditionType = 'JOCG' then ConditionAmount end ) +
        max( case when ConditionType = 'JOSG' then ConditionAmount end ) +
        max( case when ConditionType = 'JOIG' then ConditionAmount end ) +
        max( case when ConditionType = 'DIFF' then ConditionAmount end ) )                                                                                       as TotalAmount,

      // Rate values - no currency annotation needed
      // Rate values - with exchange rate applied
      max(
          case
            when ConditionType = 'PPR0'
            then ConditionRateValue * coalesce(_BillingDocument.AccountingExchangeRate, 1)
            else 0
          end
        )                                                                                                                                                        as BasicRate,
      max( case when ConditionType = 'JOCG' then ConditionRateValue end )                                                                                        as CGSTRate,
      max( case when ConditionType = 'JOSG' then ConditionRateValue end )                                                                                        as SGSTRate,
      max( case when ConditionType = 'JOIG' then ConditionRateValue end )                                                                                        as IGSTRate,

      // TCS Rate
      max( case when ConditionType = 'JTC2' then ConditionRateValue else 0 end )                                                                                 as TCSRate,

      // Total Tax Rate (CGST + SGST + IGST + SGST) - keeping column name as TaxRate
      ( max( case when ConditionType = 'JOCG' then ConditionRateValue else 0 end ) +
        max( case when ConditionType = 'JOIG' then ConditionRateValue else 0 end ) +
        max( case when ConditionType = 'JOSG' then ConditionRateValue else 0 end ) )                                                                             as TaxRate,

      // Total Tax Rate (CGST + SGST + IGST)
      ( max( case when ConditionType = 'JOCG' then ConditionRateValue end ) +
        max( case when ConditionType = 'JOSG' then ConditionRateValue end ) +
        max( case when ConditionType = 'JOIG' then ConditionRateValue end ) )                                                                                    as TotalTaxRate,

      // Basic Amount as DECIMAL for calculation
      cast( max( case when ConditionType = 'PPR0' then ConditionAmount end ) as abap.dec(15,2) )                                                                 as BasicAmountDecimal,

      // FC Rate - Use COALESCE to handle NULL
      max(
      case when ConditionType = 'PPR0' and _BillingDocument.DistributionChannel = '20'
        then ConditionRateValue
        else 0
      end
      )                                                                                                                                                          as FCRate,
//      // FC Amount - Calculate using the DECIMAL version of Basic Amount
//      case
//          when _BillingDocument.DistributionChannel = '20'
//          then coalesce(
//            cast( max( case when ConditionType = 'PPR0' then ConditionAmount end ) as abap.dec(15,2) )
//            * cast( _BillingItem.BillingQuantity as abap.dec(15,2) ), 0
//          )
//          else cast( 0 as abap.dec(15,2) )
//        end        
// FC Amount = FC Rate * Billing Quantity
        case
            when _BillingDocument.DistributionChannel = '20'
            then
                cast(
                    max(
                        case
                            when ConditionType = 'PPR0'
                            then ConditionRateValue
                            else 0
                        end
                    ) as abap.dec(15,2)
                )
                *
                cast(
                    _BillingItem.BillingQuantity as abap.dec(15,2)
                )
            else cast(0 as abap.dec(15,2)) end as FCAmount                                                                                                                                              

}
group by
  BillingDocument,
  BillingDocumentItem,
  _BillingDocument.TransactionCurrency,
  _BillingDocument.DistributionChannel,
  _BillingDocument.AccountingExchangeRate,
  _BillingItem.BillingQuantity
