@AccessControl.authorizationCheck: #MANDATORY
@Metadata.allowExtensions: true
@ObjectModel.sapObjectNodeType.name: 'ZDTSUPPLIER_DTS'
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity zr_supplierdtsd
  as select from zdt_supplier_dts
{
  key uiid              as Uiid,
      prdorder          as Prdorder,
      material          as Material,
      supplier          as Supplier,
      operation         as Operation,
      operationtext     as Operationtext,
      plant             as Plant,
      quantity          as Quantity,
      postingdate       as PostingDate,
      confirmationgroup as ConfirmationGroup,
      confirmationno    as ConfirmationNo,
      @Semantics.systemDateTime.createdAt: true
      createdat         as Createdat,
      @Semantics.user.createdBy: true
      createdby         as Createdby,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby     as Lastchangedby,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      lastchangedat     as Lastchangedat
}
