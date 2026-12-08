@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'CUSTOMER_RETURN_REGISTER Report CDS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CUSTOMER_RETURN_REGISTER
  as select from    I_BillingDocument              as billdoc

    inner join      I_BillingDocumentItem          as billdocitem        on billdocitem.BillingDocument = billdoc.BillingDocument

    left outer join I_BillingDocumentItemPrcgElmnt as ppr0               on  ppr0.BillingDocument     = billdoc.BillingDocument
                                                                         and ppr0.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                                         and ppr0.ConditionType       = 'PPR0'

    left outer join I_BillingDocumentItemPrcgElmnt as zpac               on  zpac.BillingDocument     = billdoc.BillingDocument
                                                                         and zpac.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                                         and zpac.ConditionType       = 'ZPAC'

    left outer join I_BillingDocumentItemPrcgElmnt as zfert              on  zfert.BillingDocument     = billdoc.BillingDocument
                                                                         and zfert.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                                         and zfert.ConditionType       = 'ZFRT'

    left outer join I_BillingDocumentItemPrcgElmnt as jocg               on  jocg.BillingDocument     = billdoc.BillingDocument
                                                                         and jocg.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                                         and jocg.ConditionType       = 'JOCG'

    left outer join I_BillingDocumentItemPrcgElmnt as josg               on  josg.BillingDocument     = billdoc.BillingDocument
                                                                         and josg.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                                         and josg.ConditionType       = 'JOSG'

    left outer join I_BillingDocumentItemPrcgElmnt as joig               on  joig.BillingDocument     = billdoc.BillingDocument
                                                                         and joig.BillingDocumentItem = billdocitem.BillingDocumentItem
                                                                         and joig.ConditionType       = 'JOIG'


    left outer join I_Customer                     as cust               on cust.Customer = billdoc.SoldToParty

    left outer join I_ProductPlantBasic            as prd                on  prd.Product = billdocitem.Product
                                                                         and prd.Plant   = billdocitem.Plant

    left outer join I_Businesspartnertaxnumber     as bptaxno            on bptaxno.BusinessPartner = billdoc.SoldToParty

    left outer join I_CustomerReturn               as custr              on custr.CustomerReturn = billdocitem.SalesDocument

    left outer join ZI_HelperJournalItem           as _HelperJournalItem on  billdocitem.BillingDocument     = _HelperJournalItem.ReferenceDocument
                                                                         and billdocitem.BillingDocumentItem = _HelperJournalItem.ReferenceDocumentItem

    left outer join I_Plant                        as plt                on plt.Plant = billdocitem.Plant
{
  key billdoc.BillingDocument,
  key billdocitem.BillingDocumentItem,
      billdocitem.Plant,
      plt.PlantName,
      billdoc.BillingDocumentType,
      billdoc.BillingDocumentDate,
      cust.Customer,
      cust.CustomerName,
      billdocitem.Material,
      billdocitem.BillingDocumentItemText,
      billdocitem.BaseUnit,

      @Semantics.quantity.unitOfMeasure: 'BaseUnit'
      billdocitem.BillingQuantity,

      billdoc.TransactionCurrency,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( coalesce( cast( ppr0.ConditionRateValue as abap.dec( 23, 2 ) ), 0 )
            * billdoc.AccountingExchangeRate
            as abap.dec( 23, 2 ) )                                                                  as Rate,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( coalesce( cast( ppr0.ConditionAmount as abap.dec( 23, 2 ) ), 0 )
            * billdoc.AccountingExchangeRate
            as abap.dec( 23, 2 ) )                                                                  as BasicAmount,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( ( coalesce( cast( ppr0.ConditionAmount as abap.dec( 23, 2 ) ), 0 )
            + coalesce( cast( zpac.ConditionAmount as abap.dec( 23, 2 ) ), 0 )
            + coalesce( cast( zfert.ConditionAmount as abap.dec( 23, 2 ) ), 0 ) )
            * billdoc.AccountingExchangeRate
            as abap.dec( 23, 2 ) )                                                                  as AssessableAmount,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( coalesce( cast( jocg.ConditionAmount as abap.dec( 23, 2 ) ), 0 ) as abap.dec( 23, 2 ) ) as CGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( coalesce( cast( josg.ConditionAmount as abap.dec( 23, 2 ) ), 0 ) as abap.dec( 23, 2 ) ) as SGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( coalesce( cast( joig.ConditionAmount as abap.dec( 23, 2 ) ), 0 )
            * billdoc.AccountingExchangeRate
            as abap.dec( 23, 2 ) )                                                                  as IGST,

      @Semantics.amount.currencyCode: 'TransactionCurrency'
      cast( cast( billdocitem.TaxAmount as abap.dec( 23, 2 ) )
            * billdoc.AccountingExchangeRate
            as abap.dec( 23, 2 ) )                                                                  as Total,

      billdoc.YY1_Remark_BDH                                                                        as Narration,

      _HelperJournalItem.GLAccount                                                                  as GLAccount,
      _HelperJournalItem.GLAccountName                                                              as GLAccountName,

      case
       when _HelperJournalItem.GLAccount is not initial
        and _HelperJournalItem.GLAccountName is not initial
       then
         concat_with_space(
           _HelperJournalItem.GLAccount,
           concat( concat( '(', _HelperJournalItem.GLAccountName ), ')' ),
           1
         )
       else coalesce(_HelperJournalItem.GLAccount, '')
      end                                                                                           as GLAccount2,

      custr.PurchaseOrderByCustomer                                                                 as PartyBillNo,
      custr.CustomerPurchaseOrderDate                                                               as PartyBillDate,
      prd.ConsumptionTaxCtrlCode                                                                    as HSNNo,
      bptaxno.BPTaxNumber                                                                       as Customer_GST_No
}
where
      custr.CustomerReturnType    =  'CBAR'
  and billdoc.BillingDocumentType != 'S2'
