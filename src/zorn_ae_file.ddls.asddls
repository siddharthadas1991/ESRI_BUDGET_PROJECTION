@EndUserText.label: 'Budget Upload - File'
define root abstract entity ZORN_AE_FILE
{
  @EndUserText.label: 'Excel File'
  @Semantics.largeObject: { mimeType: 'MimeType',
                            fileName: 'FileName',
                            acceptableMimeTypes: [ 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet' ],
                            contentDispositionPreference: #INLINE }
  Attachment : abap.rawstring;

  @Semantics.mimeType: true
  @UI.hidden : true
  MimeType   : abap.char(128);

  @UI.hidden : true
  FileName   : abap.char(128);
}
