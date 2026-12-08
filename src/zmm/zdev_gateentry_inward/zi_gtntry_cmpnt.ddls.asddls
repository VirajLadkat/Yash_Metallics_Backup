//@AbapCatalog.viewEnhancementCategory: [#NONE]
//@AccessControl.authorizationCheck: #NOT_REQUIRED
//@EndUserText.label: 'Gate Enrty Inward Component Data'
//@Metadata.ignorePropagatedAnnotations: true
//define view entity ZI_GTNTRY_CMPNT
//  as select from zdt_gtntry_cmpnt
//  association to parent ZI_GATEENTRY_IN as _Head on _Head.Gateentrynumber = $projection.Gateentrynumber
//{
//  key indexno                  as Indexno,
//  key gateentrynumber          as Gateentrynumber,
//  key componentcode            as Componentcode,
//      purchaseorder            as Purchaseorder,
//      poitem                   as Poitem,
//      componentname            as Componentname,
//      @Semantics.quantity.unitOfMeasure: 'Unitofmeasure'
//      componentquantity        as Componentquantity,
//      unitofmeasure            as Unitofmeasure,
//      componentissuenumber     as Componentissuenumber,
//      componentissueitemnumber as Componentissueitemnumber,
//      createdby                as Createdby,
//      createdat                as Createdat,
//      lastchangedby            as Lastchangedby,
//      lastchangedat            as Lastchangedat,
//      locallastchangedat       as Locallastchangedat,
//      _Head
//}

@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Enrty Inward Component Data'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GTNTRY_CMPNT
  as select from zdt_gtntry_cmpnt
  association to parent ZI_GATEENTRY_IN as _Head on  _Head.Gateentrynumber = $projection.Gateentrynumber
                                                and _Head.Purchaseorder   = $projection.Purchaseorder
{
  key indexno                  as Indexno,
  key gateentrynumber          as Gateentrynumber,
  key componentcode            as Componentcode,
      purchaseorder            as Purchaseorder,
      poitem                   as Poitem,
      componentname            as Componentname,
      @Semantics.quantity.unitOfMeasure: 'Unitofmeasure'
      componentquantity        as Componentquantity,
      unitofmeasure            as Unitofmeasure,
      componentissuenumber     as Componentissuenumber,
      componentissueitemnumber as Componentissueitemnumber,
      createdby                as Createdby,
      createdat                as Createdat,
      lastchangedby            as Lastchangedby,
      lastchangedat            as Lastchangedat,
      locallastchangedat       as Locallastchangedat,
      _Head
}
