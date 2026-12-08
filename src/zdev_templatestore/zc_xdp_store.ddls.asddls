@EndUserText.label: 'XDP Store - Projection'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@UI.presentationVariant:
[{
  sortOrder      : [{ by: 'Version', direction: #DESC }]
}]
define view entity ZC_XDP_STORE
  as projection on ZI_XDP_STORE
{
  key  Templatename,
  key  Versionuuid,
       Version,

       Formtemplate,
       Mimetype,
       Filename,
       Isactive,

       @Semantics.user.createdBy: true
       Createdby          as Createdby,
       @Semantics.systemDateTime.createdAt: true
       Createdat          as Createdat,
       @Semantics.user.localInstanceLastChangedBy: true
       Lastchangedby      as Lastchangedby,
       @Semantics.systemDateTime.lastChangedAt: true
       Lastchangedat      as Lastchangedat,
       @Semantics.systemDateTime.localInstanceLastChangedAt: true
       Locallastchangedat as Locallastchangedat,

       _Head : redirected to parent ZC_FORM_TEMP
}
