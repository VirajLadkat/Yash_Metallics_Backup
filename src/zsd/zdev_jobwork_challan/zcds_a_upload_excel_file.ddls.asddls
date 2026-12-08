@EndUserText.label: 'Action Param for Uploading Excel'
define root abstract entity ZCDS_A_UPLOAD_EXCEL_File
{
  // Dummy is a dummy field
  @UI.hidden        : true
  dummy             : abap_boolean;
  _StreamProperties : association [1] to zcds_a_upload_excel on 1 = 1;

}
