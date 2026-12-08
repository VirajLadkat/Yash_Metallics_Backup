@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'BUDGET LINE REPORT CDS-5'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_BudgetRep_Asset
  as select from I_FixedAsset as asset
{
  key asset.AssetClass,
  key asset.CompanyCode,
  key asset.InvestmentProjectWBSElement_2,
      asset.MasterFixedAsset,
      asset.FixedAssetDescription,
      asset.OriginalMasterFixedAsset,
      asset.Supplier
}
