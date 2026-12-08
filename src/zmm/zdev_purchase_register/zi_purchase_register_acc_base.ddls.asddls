@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZI_PURCHASE_REGISTER_ACC_BASE'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_PURCHASE_REGISTER_ACC_BASE as select from I_OperationalAcctgDocItem as oitem

    left outer join       I_GLAccountText           as gl on  gl.GLAccount = oitem.GLAccount
                                                          and gl.Language  = $session.system_language


{
  key oitem.CompanyCode,
  key oitem.AccountingDocument,
  key oitem.FiscalYear,
  key oitem.AccountingDocumentItem,
      oitem.Plant,
      oitem.OriginalReferenceDocument,
      oitem.AccountingDocumentType,
      oitem.GLAccount,
      gl.GLAccountName,
      gl.GLAccountLongName,
      oitem.TransactionTypeDetermination,
      oitem.AccountingDocumentItemType


}
where
       oitem.AccountingDocumentType       = 'WE'
  and(
       oitem.TransactionTypeDetermination = 'BSX'
    or oitem.TransactionTypeDetermination = 'KBS'
  )
  and  oitem.AccountingDocumentItemType   = 'M'
