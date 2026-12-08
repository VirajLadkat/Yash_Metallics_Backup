
@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Bank Reco Closing Balance'
@Metadata.ignorePropagatedAnnotations: true

define view entity ZI_BANKRECO_CLOSINGBAL
  with parameters
    p_from_date    : abap.dats,
    p_to_date      : abap.dats,
    p_house_bank   : abap.char(5),
    p_company_code : abap.char(4)

  as select from I_OperationalAcctgDocItem as a

    left outer join I_JournalEntryItem as JE
      on  JE.CompanyCode             = a.CompanyCode
      and JE.AccountingDocument      = a.AccountingDocument
      and JE.FiscalYear              = a.FiscalYear
      and JE.AccountingDocumentItem  = a.AccountingDocumentItem

{
    key cast( 'X' as abap.char(1) ) as ResultKey,

    cast(
        sum( JE.DebitAmountInCoCodeCrcy )
        as abap.dec(23,2)
    ) as TotalDebit,

    cast(
        sum( JE.CreditAmountInCoCodeCrcy )
        as abap.dec(23,2)
    ) as TotalCredit,

    cast(
        sum( JE.DebitAmountInCoCodeCrcy )
        - sum( JE.CreditAmountInCoCodeCrcy )
        as abap.dec(23,2)
    ) as ClosingBalance

}

where
      a.CompanyCode = $parameters.p_company_code
  and a.HouseBank = $parameters.p_house_bank
  and a.PostingDate >= $parameters.p_from_date
  and a.PostingDate <= $parameters.p_to_date
  and a.HouseBank <> ''
  and JE.Ledger = '0L'
;
