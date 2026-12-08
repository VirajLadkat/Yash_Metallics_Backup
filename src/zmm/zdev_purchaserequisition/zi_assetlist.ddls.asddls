@AbapCatalog.viewEnhancementCategory: [#NONE] 
@AccessControl.authorizationCheck: #NOT_ALLOWED 
@EndUserText.label: 'Data definition for Asset list' 
@Metadata.ignorePropagatedAnnotations: true 

define view entity ZI_AssetList as select from I_FixedAsset as a { 
  key a.CompanyCode,
  key a.MasterFixedAsset,
  key a.FixedAsset, // Asset Subnumber
      a.AssetClass, 
      a.FixedAssetExternalID,
      concat(a.MasterFixedAsset, a.FixedAsset) as AssetInternalId,
      a.FixedAssetDescription, 
      a.AssetAccountDetermination 
}
