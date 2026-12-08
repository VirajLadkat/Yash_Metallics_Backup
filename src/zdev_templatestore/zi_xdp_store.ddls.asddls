@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Form Template XDP Store'
@UI.presentationVariant:
[{
  sortOrder      : [{ by: 'Version', direction: #DESC }]
}]
define view entity ZI_XDP_STORE
  as select from zdt_xdp_store
  association to parent ZI_FORM_TEMP as _Head on $projection.Templatename = _Head.Templatename
{
  key templatename       as Templatename,
  key versionuuid        as Versionuuid,
      version            as Version,
      @Semantics.largeObject:
            {
              mimeType    : 'Mimetype',
              fileName    : 'Filename',
              contentDispositionPreference: #ATTACHMENT
            }
      formtemplate       as Formtemplate,
      @Semantics.mimeType: true
      mimetype           as Mimetype,
      filename           as Filename,
      isactive           as Isactive,

      @Semantics.user.createdBy: true
      createdby          as Createdby,
      @Semantics.systemDateTime.createdAt: true
      createdat          as Createdat,
      @Semantics.user.localInstanceLastChangedBy: true
      lastchangedby      as Lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat      as Lastchangedat,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchangedat as Locallastchangedat,

      _Head
}
