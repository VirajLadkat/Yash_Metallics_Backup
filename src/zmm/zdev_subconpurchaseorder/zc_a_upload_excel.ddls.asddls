@EndUserText.label: 'Upload The Excel Format'
define root abstract entity ZC_A_UPLOAD_EXCEL

{
   @Semantics.largeObject.mimeType: 'MimeType'
  @Semantics.largeObject.fileName: 'FileName'
  @Semantics.largeObject.contentDispositionPreference: #INLINE
  StreamProperty : abap.rawstring(0);
  
  @UI.hidden: true
  MimeType : abap.char(128);
  
  @UI.hidden: true
  FileName : abap.char(128);
    
}
