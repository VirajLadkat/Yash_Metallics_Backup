@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ZDT_TOOLINGBOM CBO data definition'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_TOOLINGBOM
  as select from zdt_toolingbom
  composition [0..*] of ZI_TOOLBOMCOMP as _BOMComponent
{
  key headerid           as Headerid,
      bomno              as Bomno,
      product            as Product,
      productdescription as Productdescription,
      plant              as Plant,
      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,  
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat      as Lastchangedat,
      _BOMComponent
}
