@EndUserText.label: 'Action Param For Uploading Excel'
define root abstract entity ZC_A_UPLOAD_EXCEL_FILE
{
   @UI.hidden        : true
  dummy             : abap_boolean;
  _StreamProperties : association [1] to ZC_A_UPLOAD_EXCEL on 1 = 1;
    
}
