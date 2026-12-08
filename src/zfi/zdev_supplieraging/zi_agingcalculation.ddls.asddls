//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Data definition for aging calculation'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_AgingCalculation as select from data_source_name
//{
//    
//}

//@AccessControl.authorizationCheck: #CHECK
//@EndUserText.label: 'Shows Open Docs As On Final'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_AgingCalculation
//with parameters AsOnDate : datum 
//as select from ZI_OpenItems( AsOnDate: $parameters.AsOnDate)
//{
//    key DocNo,
//    key CompanyCode,
//    key Plant,
//    AccountingDocument,
//    DocumentDate,
//    PostingDate,
//    ClearingDate,
//    ClearingJournalEntry,
//    AccountingDocumentType,
//    Supplier,
//    DebitCreditCode,
//    ClearingIsReversed,
//    DZRec,
//    PartyName, 
//    Open_On_Key_Date,
//    
//    sum( case when dats_days_between( PostingDate, $parameters.AsOnDate ) < 0 then 
//            Amt 
//            else 
//            0  end ) as Amt_NotDue,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 0 and 30
//        then Amt 
//        else 0
//      end
//    ) as Amt_0_30,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 31 and 60
//        then Amt
//        else 0
//      end
//    ) as Amt_31_60,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 61 and 90
//        then Amt 
//        else 0
//      end
//    ) as Amt_61_90,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 91 and 120
//        then Amt
//        else 0
//      end
//    ) as Amt_91_120,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 121 and 150
//        then Amt 
//        else 0
//      end
//    ) as Amt_121_150,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 151 and 180
//        then Amt 
//        else 0
//      end
//    ) as Amt_151_180,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate )
//             between 181 and 210
//        then Amt 
//        else 0
//      end
//    ) as Amt_181_210,
//    sum(
//      case
//        when dats_days_between( PostingDate, $parameters.AsOnDate ) > 210
//        then Amt 
//        else 0
//      end
//    ) as Amt_210_Plus,
//    DueCalculationBaseDate
//} where ((ClearingDate = '00000000' or ClearingDate > $parameters.AsOnDate ) or  (PostingDate >=$parameters.AsOnDate) or (ClearingDate >$parameters.AsOnDate) )
//and DZRec = 1 and Open_On_Key_Date = $parameters.AsOnDate
//group by DocNo, AccountingDocument, DocumentDate, PostingDate, ClearingDate, ClearingJournalEntry, AccountingDocumentType, Supplier, DebitCreditCode,
//    ClearingIsReversed, DZRec, PartyName, Open_On_Key_Date, DueCalculationBaseDate, CompanyCode,Plant
//
//    

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Shows Open Docs As On Final'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AgingCalculation
with parameters AsOnDate : datum
as select from ZI_OpenItems( AsOnDate: $parameters.AsOnDate)
{
    key DocNo,
    key CompanyCode,
    key Plant,
    AccountingDocument,
    DocumentDate,
    PostingDate,
    ClearingDate,
    ClearingJournalEntry,
    AccountingDocumentType,
    Supplier,
    DebitCreditCode,
    ClearingIsReversed,
    DZRec,
    PartyName,
    Open_On_Key_Date,

    sum( case when dats_days_between( PostingDate, $parameters.AsOnDate ) < 0 then
            Amt
            else
            0  end ) as Amt_NotDue,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 0 and 30
        then Amt
        else 0
      end
    ) as Amt_0_30,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 31 and 60
        then Amt
        else 0
      end
    ) as Amt_31_60,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 31 and 45
        then Amt
        else 0
      end
    ) as Amt_31_45,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 46 and 60
        then Amt
        else 0
      end
    ) as Amt_46_60,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 61 and 90
        then Amt
        else 0
      end
    ) as Amt_61_90,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 91 and 120
        then Amt
        else 0
      end
    ) as Amt_91_120,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 121 and 150
        then Amt
        else 0
      end
    ) as Amt_121_150,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 151 and 180
        then Amt
        else 0
      end
    ) as Amt_151_180,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate )
             between 181 and 210
        then Amt
        else 0
      end
    ) as Amt_181_210,
    sum(
      case
        when dats_days_between( PostingDate, $parameters.AsOnDate ) > 210
        then Amt
        else 0
      end
    ) as Amt_210_Plus,
    DueCalculationBaseDate
} where ((ClearingDate = '00000000' or ClearingDate > $parameters.AsOnDate ) or  (PostingDate >=$parameters.AsOnDate) or (ClearingDate >$parameters.AsOnDate) )
and DZRec = 1 and Open_On_Key_Date = $parameters.AsOnDate
group by DocNo, AccountingDocument, DocumentDate, PostingDate, ClearingDate, ClearingJournalEntry, AccountingDocumentType, Supplier, DebitCreditCode,
    ClearingIsReversed, DZRec, PartyName, Open_On_Key_Date, DueCalculationBaseDate, CompanyCode,Plant
