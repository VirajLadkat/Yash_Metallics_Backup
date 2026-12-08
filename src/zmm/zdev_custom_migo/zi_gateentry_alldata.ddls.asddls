@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Gate Entry Data from all Custom Table'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_GATEENTRY_ALLDATA
  as select from    zdt_gateentry_in as a
    left outer join zdt_gtentry_item as _item      on _item.gateentrynumber = a.gateentrynumber
    left outer join zdt_gtntry_cmpnt as _Component on _Component.gateentrynumber = a.gateentrynumber
{
  key a.gateentrynumber                   as GateEntryNumber,
      a.purchaseorder                     as PurchaseOrder,
      _item.purchaseorder                 as PONumber,
      _item.poitem                        as Item,
      _item.material,
      _item.materialdescription           as Description,
      _item.componentissuenumber          as ComponentIssueNumber_1,
      _Component.componentcode            as ComponentCode,
      _Component.componentname            as ComponentName,
      @Semantics.quantity.unitOfMeasure: 'UnitOfMeasure'
      _Component.componentquantity        as ComponentQuantity,
      _Component.unitofmeasure            as UnitOfMeasure,
      _Component.componentissuenumber     as ComponentIssueNumber,
      _Component.componentissueitemnumber as ComponentIssueItemNumber,
      a.dcnumber                          as DCNumber,
      a.plant,
      _item.purchaseordertype             as POType

}
where
     _item.purchaseordertype = 'ZSB1'
  or _item.purchaseordertype = 'ZSB2'
  or _item.purchaseordertype = 'ZSB3'
  or _item.purchaseordertype = 'ZSB4'
