//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Data definition for Customer open items'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_CustomerOpenItems as select from data_source_name
//{
//    
//}
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Shows Open Docs As On'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_CustomerOpenItems 
with parameters AsOnDate : datum     
as select from I_OperationalAcctgDocItem inner join I_BusinessPartner on I_BusinessPartner.BusinessPartner = I_OperationalAcctgDocItem.Customer 
{
    key concat(cast(I_OperationalAcctgDocItem.AccountingDocument as abap.char(15) ), concat( '~', I_OperationalAcctgDocItem.AccountingDocumentType)) as DocNo,
    I_OperationalAcctgDocItem.AccountingDocument,
    I_OperationalAcctgDocItem.DocumentDate,
    I_OperationalAcctgDocItem.PostingDate,
    I_OperationalAcctgDocItem.ClearingDate,
    I_OperationalAcctgDocItem.NetDueDate,
    I_OperationalAcctgDocItem.DueCalculationBaseDate,
    I_OperationalAcctgDocItem.ClearingJournalEntry, 
    I_OperationalAcctgDocItem.AccountingDocumentType,
    I_OperationalAcctgDocItem.Customer,
    I_OperationalAcctgDocItem.Supplier,
    I_OperationalAcctgDocItem.DebitCreditCode,
    cast(I_OperationalAcctgDocItem.AmountInCompanyCodeCurrency as abap.dec( 18, 2 )) as Amt,
    I_OperationalAcctgDocItem.FiscalPeriod,
    I_OperationalAcctgDocItem.FiscalYear,
    I_OperationalAcctgDocItem.PostingKey,
    I_OperationalAcctgDocItem.ClearingIsReversed,
    I_BusinessPartner.BusinessPartnerName as PartyName,
    I_OperationalAcctgDocItem.CompanyCode,
    I_OperationalAcctgDocItem.Plant,
    case when I_OperationalAcctgDocItem.AccountingDocumentType = 'DZ' and  I_OperationalAcctgDocItem.AccountingDocument = I_OperationalAcctgDocItem.ClearingJournalEntry  then 
        0
    when I_OperationalAcctgDocItem.AccountingDocumentType = 'DZ' and  I_OperationalAcctgDocItem.AccountingDocument <> I_OperationalAcctgDocItem.ClearingJournalEntry and I_OperationalAcctgDocItem.ClearingDate <= $parameters.AsOnDate  and I_OperationalAcctgDocItem.ClearingJournalEntry is not null and I_OperationalAcctgDocItem.ClearingDate <> '00000000' then 
        0
    when I_OperationalAcctgDocItem.AccountingDocumentType = 'DA' and  I_OperationalAcctgDocItem.AccountingDocument = I_OperationalAcctgDocItem.ClearingJournalEntry  then 
        0
    when I_OperationalAcctgDocItem.AccountingDocumentType = 'DA' and  I_OperationalAcctgDocItem.AccountingDocument <> I_OperationalAcctgDocItem.ClearingJournalEntry and I_OperationalAcctgDocItem.ClearingDate <= $parameters.AsOnDate and I_OperationalAcctgDocItem.ClearingJournalEntry is not null and I_OperationalAcctgDocItem.ClearingDate <> '00000000' then 
        0
    when I_OperationalAcctgDocItem.AccountingDocumentType = 'DG' and  I_OperationalAcctgDocItem.AccountingDocument = I_OperationalAcctgDocItem.ClearingJournalEntry  then 
        0
    when I_OperationalAcctgDocItem.AccountingDocumentType = 'DG' and  I_OperationalAcctgDocItem.AccountingDocument <> I_OperationalAcctgDocItem.ClearingJournalEntry and I_OperationalAcctgDocItem.ClearingDate <= $parameters.AsOnDate and I_OperationalAcctgDocItem.ClearingJournalEntry is not null and I_OperationalAcctgDocItem.ClearingDate <> '00000000' then 
        0
    when I_OperationalAcctgDocItem.AccountingDocumentType = 'RV' and  I_OperationalAcctgDocItem.AccountingDocument <> I_OperationalAcctgDocItem.ClearingJournalEntry and I_OperationalAcctgDocItem.ClearingJournalEntry is not null and I_OperationalAcctgDocItem.ClearingDate <> '00000000' and I_OperationalAcctgDocItem.ClearingDate <= $parameters.AsOnDate   then 
        0
    else
        1 
    end as DZRec,   
    case when  (I_OperationalAcctgDocItem.PostingDate <= $parameters.AsOnDate or I_OperationalAcctgDocItem.ClearingDate is null or I_OperationalAcctgDocItem.ClearingDate > $parameters.AsOnDate)
    then
        $parameters.AsOnDate
    else
       $session.system_date
    end as Open_On_Key_Date
} where   
    (I_OperationalAcctgDocItem.AccountingDocumentType <> 'WE' and I_OperationalAcctgDocItem.AccountingDocumentType <> 'WL' and I_OperationalAcctgDocItem.AccountingDocumentType <> 'AB')
    and I_OperationalAcctgDocItem.PostingDate <= $parameters.AsOnDate
    and I_OperationalAcctgDocItem.FiscalYear <> '0000'   
