@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Customer return ztable data definition'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_CUSTRETURN as select from zdt_custreturn
{
    key uiid as Uiid,
    key salesdocument as Salesdocument,
    key salesdocumentitem as Salesdocumentitem,
    key inspectionlot as Inspectionlot,
    customer as Customer,
    customername as Customername,
    plant as Plant,
    product as Product,
    productdes as Productdes,
    orderquantity as Orderquantity,
    date1 as Date1,
    storagelocation as Storagelocation,
    description as Description,
    materialdocument as Materialdocument,
    createdat as Createdat,
    createdby as Createdby,
    lastchangedby as Lastchangedby,
    lastchangedat as Lastchangedat
}
