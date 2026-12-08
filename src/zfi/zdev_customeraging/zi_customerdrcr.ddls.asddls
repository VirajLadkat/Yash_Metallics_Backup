@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer Debit Credit Data'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_CustomerDrCr
  as select from I_OperationalAcctgDocItem as Item

    left outer join I_Customer as Customer
      on Customer.Customer = Item.Customer

{
  key Item.CompanyCode         as CompanyCode,
  key Item.Customer            as Customer,
  key Item.CompanyCodeCurrency as Currency,

      Customer.CustomerName    as PartyName,

      @Semantics.amount.currencyCode: 'Currency'
      sum(
        case
          when Item.AmountInCompanyCodeCurrency > 0
          then Item.AmountInCompanyCodeCurrency
          else cast( 0 as abap.curr(23,2) )
        end
      ) as DebitAmount,

      @Semantics.amount.currencyCode: 'Currency'
      sum(
        case
          when Item.AmountInCompanyCodeCurrency < 0
          then Item.AmountInCompanyCodeCurrency * -1
          else cast( 0 as abap.curr(23,2) )
        end
      ) as CreditAmount
}

where
      Item.FinancialAccountType = 'D'
  and Item.Customer <> ''

group by
  Item.CompanyCode,
  Item.Customer,
  Item.CompanyCodeCurrency,
  Customer.CustomerName
