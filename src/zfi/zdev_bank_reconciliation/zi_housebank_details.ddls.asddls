@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'House Bank Account Details'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_HOUSEBANK_DETAILS
  as select from I_HouseBankAccountLinkage
{
  key CompanyCode,
  key HouseBank,
  key HouseBankAccount,
      CompanyCodeName,
      BankName,
      BankNumber,
      BankInternalID,
      BankCountry,
      BankAccount,
      BankAccountDescription
}
