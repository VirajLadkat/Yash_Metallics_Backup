@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_OUTGOING_CHECKS'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_OUTGOING_CHECKS as select from I_OutgoingCheck
{
    key PaymentCompanyCode,
    key HouseBank,
    key HouseBankAccount,
    key PaymentMethod,
    key OutgoingCheque,
    PaymentDocument,
    ChequePaymentDate,
    @Semantics.amount.currencyCode: 'PaymentCurrency'
    PaidAmountInPaytCurrency,
    Supplier,
    PaymentCurrency,
    PayeeName,
    PayeeAdditionalName
}
