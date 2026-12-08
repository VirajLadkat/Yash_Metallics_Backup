@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Data definition for GL Accounts'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GLAccounts as select from I_GLAccount as a

association [0..*] to I_GlAccountTextInCompanycode as _Text                       on  a.CompanyCode = _Text.CompanyCode
                                                                                    and a.GLAccount   = _Text.GLAccount
{
    key a.GLAccount,
    key a.CompanyCode,
        a.CompanyCodeName,
        _Text.GLAccountLongName,
        _Text.GLAccountName
}
