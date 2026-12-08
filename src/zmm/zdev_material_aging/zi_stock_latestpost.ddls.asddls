@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View for Latest Posting Date'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_STOCK_LATESTPOST 
  with parameters  p_selectiondate : abap.dats
 as select from I_MaterialDocumentItem_2
{
  key Material                        as Product,
  key Plant                            as Plant,
  key StorageLocation                  as StorageLocation,
      MaterialBaseUnit                as MaterialBaseUnit,
      max( PostingDate )              as LatestPostingDate
}

where PostingDate <= $parameters.p_selectiondate
group by Material, Plant, StorageLocation, MaterialBaseUnit
