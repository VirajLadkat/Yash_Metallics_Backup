@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Line Rejection CBO Data Definition'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_LINEREJ
  as select from zdt_linerej
{
  key manufacturingorder,
      operationorphase,
      confirmationgroup,
      orderconfirmation,
      totalweight,
      materialdocument,
      createdat,
      createdby,
      lastchangedby,
      lastchangedat
}
