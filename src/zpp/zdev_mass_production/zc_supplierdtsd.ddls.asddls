@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZDTSUPPLIER_DTS'
}
@AccessControl.authorizationCheck: #MANDATORY
define root view entity zc_supplierdtsd
  provider contract transactional_query
  as projection on zr_supplierdtsd
  association [1..1] to zr_supplierdtsd as _BaseEntity on $projection.Uiid = _BaseEntity.Uiid
{
  key Uiid,
      Prdorder,
      Material,
      Supplier,
      Operation,
      Operationtext,
      Plant,
      Quantity,
      PostingDate,
      ConfirmationGroup,
      ConfirmationNo,
      @Semantics: {
        systemDateTime.createdAt: true
      }
      Createdat,
      @Semantics: {
        user.createdBy: true
      }
      Createdby,
      @Semantics: {
        user.localInstanceLastChangedBy: true
      }
      Lastchangedby,
      @Semantics: {
        systemDateTime.localInstanceLastChangedAt: true
      }
      Lastchangedat,
      _BaseEntity
}
